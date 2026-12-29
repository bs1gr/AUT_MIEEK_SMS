"""What the PDF exports actually draw: on the page, readable, and complete.

Found by the v1.18.90 smoke test (they were in v1.18.89 too): the grades and daily performance
tables were wider than the page, so their outer columns were cut off; three labels of the
analytics summary were white on white; and a count of 0 was drawn as an empty cell. The same
files also passed typed text to ReportLab as markup, so "a<b" in a note failed the whole export.
"""

import io
import re
from datetime import date

import pytest
from pypdf import PdfReader
from pypdf.generic import ContentStream

from backend.models import Course, CourseEnrollment, DailyPerformance, Grade, Student


def _times(m, n):
    a, b, c, d, e, f = m
    g, h, i, j, k, m2 = n
    return (a * g + b * i, a * h + b * j, c * g + d * i, c * h + d * j, e * g + f * i + k, e * h + f * j + m2)


def _drawn(content: bytes):
    """Per page: its width, the filled rectangles (x0, y0, x1, y1, colour) and where each
    piece of text starts (x, y, colour). Enough of the PDF language for ReportLab's output."""
    reader = PdfReader(io.BytesIO(content))
    for page in reader.pages:
        identity = (1, 0, 0, 1, 0, 0)
        ctm, fill, saved = identity, (0, 0, 0), []
        line, leading, pending, rects, texts = identity, 0.0, [], [], []
        for operands, operator in ContentStream(page.get_contents(), reader).operations:
            if operator == b"q":
                saved.append((ctm, fill))
            elif operator == b"Q":
                ctm, fill = saved.pop()
            elif operator == b"cm":
                ctm = _times(tuple(float(v) for v in operands), ctm)
            elif operator == b"rg":
                fill = tuple(float(v) for v in operands)
            elif operator == b"g":
                fill = (float(operands[0]),) * 3
            elif operator == b"re":
                x, y, w, h = (float(v) for v in operands)
                x0, x1 = sorted((ctm[0] * x + ctm[4], ctm[0] * (x + w) + ctm[4]))
                y0, y1 = sorted((ctm[3] * y + ctm[5], ctm[3] * (y + h) + ctm[5]))
                pending.append((x0, y0, x1, y1))
            elif operator in (b"f", b"f*", b"F", b"B", b"B*"):
                rects.extend((*r, fill) for r in pending)
                pending = []
            elif operator in (b"n", b"S"):
                pending = []
            elif operator == b"BT":
                line = identity
            elif operator == b"Tm":
                line = tuple(float(v) for v in operands)
            elif operator in (b"Td", b"TD"):
                line = _times((1, 0, 0, 1, float(operands[0]), float(operands[1])), line)
                if operator == b"TD":
                    leading = -float(operands[1])
            elif operator == b"TL":
                leading = float(operands[0])
            elif operator == b"T*":
                line = _times((1, 0, 0, 1, 0, -leading), line)
            elif operator in (b"Tj", b"TJ"):
                at = _times(line, ctm)
                texts.append((at[4], at[5], fill))
        yield float(page.mediabox.width), rects, texts


def _off_page(content: bytes) -> list[str]:
    found = []
    for width, rects, texts in _drawn(content):
        found += [f"box {x0:.0f}..{x1:.0f} of {width:.0f}" for x0, _, x1, _, _ in rects if x0 < 0 or x1 > width]
        found += [f"text at {x:.0f} of {width:.0f}" for x, _, _ in texts if not 0 <= x < width]
    return found


def _luminance(rgb) -> float:
    r, g, b = (c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def _unreadable(content: bytes) -> list[str]:
    """Text whose colour is too close to whatever is filled behind it (white paper otherwise)."""
    found = []
    for _, rects, texts in _drawn(content):
        for x, y, colour in texts:
            behind = (1, 1, 1)
            for x0, y0, x1, y1, fill in rects:
                if x0 <= x + 1 <= x1 and y0 <= y + 2 <= y1:
                    behind = fill
            high, low = sorted((_luminance(colour), _luminance(behind)), reverse=True)
            if (high + 0.05) / (low + 0.05) < 3:
                found.append(f"text at ({x:.0f}, {y:.0f}): {colour} on {behind}")
    return found


def _text(content: bytes) -> str:
    return "\n".join(page.extract_text() or "" for page in PdfReader(io.BytesIO(content)).pages)


@pytest.fixture
def greek_dataset(db):
    student = Student(
        first_name="Δέσποινα",
        last_name="Δημητρίου",
        email="despoina.dimitriou@example.com",
        student_id="SMK8204",
    )
    course = Course(course_code="AUT101", course_name="Ηλεκτρολογία Αυτοκινήτου", semester="Fall 2026")
    db.add_all([student, course])
    db.commit()
    db.add(CourseEnrollment(student_id=student.id, course_id=course.id))
    db.add(
        Grade(
            student_id=student.id,
            course_id=course.id,
            assignment_name="Εργασία",
            category="Homework",
            grade=15,
            max_grade=20,
            weight=1.0,
            date_submitted=date(2026, 12, 14),
        )
    )
    db.add(
        DailyPerformance(
            student_id=student.id,
            course_id=course.id,
            date=date(2026, 12, 14),
            category="Participation",
            score=8,
            max_score=10,
        )
    )
    db.commit()
    return student


TABLE_EXPORTS = [
    "students",
    "attendance",
    "attendance/analytics",
    "enrollments",
    "grades",
    "performance",
    "highlights",
    "courses",
]


@pytest.mark.parametrize("name", TABLE_EXPORTS)
@pytest.mark.parametrize("language", ["en", "el"])
def test_the_table_is_on_the_page_and_readable(client, greek_dataset, name, language):
    response = client.get(f"/api/v1/export/{name}/pdf", params={"lang": language})

    assert response.status_code == 200, response.text
    assert _off_page(response.content) == []
    assert _unreadable(response.content) == []


@pytest.mark.parametrize("name", ["grades", "performance"])
def test_the_wide_tables_keep_names_whole(client, greek_dataset, name):
    response = client.get(f"/api/v1/export/{name}/pdf", params={"lang": "el"})

    text = _text(response.content)
    for word in ("Δέσποινα", "Δημητρίου", "Ηλεκτρολογία", "Αυτοκινήτου"):
        assert word in text


def test_a_count_of_zero_is_printed(client, clean_db):
    response = client.get("/api/v1/export/attendance/analytics/pdf", params={"lang": "en"})

    assert response.status_code == 200, response.text
    text = _text(response.content)
    for label in ("Total Records", "Unique Students", "Unique Courses"):
        assert re.search(rf"{label}\s+0\b", text), f"no 0 after {label!r} in:\n{text}"


@pytest.mark.parametrize("language", ["en", "el"])
def test_the_analytics_summary_can_be_read(clean_db, language):
    from backend.services.analytics_export_service import AnalyticsExportService

    content = AnalyticsExportService(db=clean_db, language=language).export_dashboard_to_pdf(
        filename="summary.pdf",
        data={
            "summary": {"total_students": 4, "total_courses": 1, "average_grade": 72, "average_attendance": 0},
        },
    )

    assert _unreadable(content) == []
    assert _off_page(content) == []


@pytest.mark.parametrize("language", ["en", "el"])
def test_the_analytics_student_headings_are_not_broken(clean_db, language):
    from backend.services.analytics_export_service import AnalyticsExportService

    service = AnalyticsExportService(db=clean_db, language=language)
    data = {"students": [{"name": "Δέσποινα Δημητρίου", "student_id": "SMK8204", "courses": 1}]}
    words = _text(service.export_dashboard_to_pdf(filename="students.pdf", data=data)).split()

    headers, _rows = service.student_rows(data)
    left_out = {1, 10}  # the PDF has no student number and no course names
    broken = [w for i, h in enumerate(headers) if i not in left_out for w in h.split() if w not in words]
    assert broken == []


# Text a teacher can type that ReportLab would read as markup.
TYPED = "a<b R&D <late>"


def _assert_printed_as_typed(content: bytes):
    words = _text(content).replace("(", " ").replace(")", " ").split()
    missing = [word for word in TYPED.split() if word not in words]
    assert missing == [], _text(content)


def test_a_note_is_printed_as_typed(client, greek_dataset, db):
    db.query(DailyPerformance).one().notes = TYPED
    db.commit()

    response = client.get("/api/v1/export/performance/pdf", params={"lang": "en"})

    assert response.status_code == 200, response.text
    _assert_printed_as_typed(response.content)


@pytest.mark.parametrize("path", ["student-report/pdf/{student}", "analytics/course/{course}/pdf"])
def test_a_course_name_is_printed_as_typed(client, greek_dataset, db, path):
    course = db.query(Course).one()
    course.course_name = TYPED
    db.commit()

    url = "/api/v1/export/" + path.format(student=greek_dataset.id, course=course.id)
    response = client.get(url, params={"lang": "en"})

    assert response.status_code == 200, response.text
    _assert_printed_as_typed(response.content)


@pytest.mark.parametrize("table", ["class_averages", "course_averages"])
def test_the_analytics_labels_are_printed_as_typed(clean_db, table):
    from backend.services.analytics_export_service import AnalyticsExportService

    content = AnalyticsExportService(db=clean_db, language="en").export_dashboard_to_pdf(
        filename="labels.pdf", data={table: [{"label": TYPED, "count": 1, "average": 70}]}
    )

    _assert_printed_as_typed(content)


def _generated_report(course_title: str, highlight: str, note: str = "") -> bytes:
    from backend.services.report_exporters import generate_pdf_report

    return generate_pdf_report(
        {
            "student_name": "Δέσποινα Δημητρίου",
            "courses": [{"course_code": "AUT101", "course_title": course_title, "attendance": {"attendance_rate": 90}}],
            "highlights": [{"category": "Behaviour", "text": highlight, "date_created": "2026-12-14"}],
        },
        "en",
        course_notes={"AUT101": note},
    )


@pytest.mark.parametrize("where", ["course_title", "highlight", "note"])
def test_the_generated_report_prints_typed_text(where):
    values = {"course_title": "Electrics", "highlight": "Good work", "note": ""}
    values[where] = TYPED

    _assert_printed_as_typed(_generated_report(**values))


def test_a_long_course_note_wraps_inside_its_column():
    note = " ".join(["Attends every laboratory and finishes the work."] * 6)

    content = _generated_report("Electrics", "Good work", note)

    lines = _text(content).splitlines()
    assert max(len(line) for line in lines) < 100, lines
    assert _off_page(content) == []


# No limit on a note's length, and one taller than the page must carry on to the next one.
LONG_NOTE = " ".join(["Attends every laboratory and finishes the work."] * 80) + " LAST-WORD"


def _pages_of_a_tall_row(content: bytes, heading: str) -> list[str]:
    """The pages' texts, once each page is seen to carry the column headings once and some
    of the note under them. ReportLab's own splitting inside a row drew pages of headings."""
    pages = [page.extract_text() or "" for page in PdfReader(io.BytesIO(content)).pages]
    assert [page.count(heading) for page in pages] == [1] * len(pages)
    assert [index for index, page in enumerate(pages) if "laboratory" not in page] == []
    return pages


def test_a_note_longer_than_a_page_is_exported(client, greek_dataset, db):
    db.query(DailyPerformance).one().notes = LONG_NOTE
    db.commit()

    response = client.get("/api/v1/export/performance/pdf", params={"lang": "en"})

    assert response.status_code == 200, response.text
    pages = _pages_of_a_tall_row(response.content, "Percentage")
    assert "Δημητρίου" in pages[0]  # whose note it is, where the note starts
    assert "LAST-WORD" in pages[-1]
    assert _off_page(response.content) == []


def test_a_course_note_longer_than_a_page_is_exported():
    content = _generated_report("Electrics", "Good work", " ".join([LONG_NOTE] * 2))

    assert "LAST-WORD" in _text(content)
    assert _off_page(content) == []


def _custom_report(tmp_path, clean_db, title: str, note: str) -> bytes:
    from backend.services.custom_report_generation_service import CustomReportGenerationService

    target = tmp_path / "custom.pdf"
    CustomReportGenerationService(clean_db)._export_pdf([["AUT101", note]], ["Code", "Notes"], str(target), title)
    return target.read_bytes()


def test_the_custom_report_prints_its_typed_name(tmp_path, clean_db):
    _assert_printed_as_typed(_custom_report(tmp_path, clean_db, TYPED, "Good work"))


def test_a_custom_report_value_longer_than_a_page_is_exported(tmp_path, clean_db):
    content = _custom_report(tmp_path, clean_db, "Notes", " ".join([LONG_NOTE] * 2))

    assert "LAST-WORD" in _pages_of_a_tall_row(content, "Code")[-1]
    assert _off_page(content) == []


def test_a_background_export_value_longer_than_a_page_is_exported(tmp_path):
    from backend.services.async_export_service import _write_pdf

    target = tmp_path / "export.pdf"
    _write_pdf(str(target), "Notes", "4F46E5", ["Code", "Notes"], [["AUT101", " ".join([LONG_NOTE] * 2)]])

    assert "LAST-WORD" in _pages_of_a_tall_row(target.read_bytes(), "Code")[-1]
    assert _off_page(target.read_bytes()) == []


# The categories table takes one column per category (plan todo 97): with many of them it ran past
# the margins and then off the page, and a narrow column broke its heading in the middle of a word.
MARGIN = 36  # half an inch, in points
NAMES = ["Homework", "Participation", "Laboratory", "Presentation", "Coursework", "Attendance"]


def _categories_pdf(db, language: str, headings: list[str]) -> bytes:
    from backend.services.analytics_export_service import AnalyticsExportService

    cells = [float(60 + i % 40) for i in range(len(headings))]
    students = [
        {"name": name, "cells": cells, "signals": ["difficulty"] * len(headings)}
        for name in ("Δέσποινα Δημητρίου", "Ανδρέας Παπαδόπουλος")
    ]
    categories = {"columns": headings, "averages": cells, "students": students}
    service = AnalyticsExportService(db=db, language=language)
    return service.export_dashboard_to_pdf(filename="categories.pdf", data={"categories": categories})


@pytest.mark.parametrize("language", ["en", "el"])
@pytest.mark.parametrize("count", [3, 13, 14, 16, 40])
def test_the_categories_table_stays_within_the_margins(clean_db, language, count):
    # A number after each name tells the columns apart.
    headings = [f"{NAMES[i % len(NAMES)]} {i + 101}" for i in range(count)]

    content = _categories_pdf(clean_db, language, headings)

    outside = [
        f"{x0:.0f}..{x1:.0f} of {width:.0f}"
        for width, rects, _ in _drawn(content)
        for x0, _, x1, _, _ in rects
        if x0 < MARGIN - 0.5 or x1 > width - MARGIN + 0.5
    ]
    assert outside == []
    words = _text(content).split()
    assert [word for heading in headings for word in heading.split() if word not in words] == []
    assert [number for number in (h.split()[1] for h in headings) if words.count(number) != 1] == []


def test_every_part_of_a_split_categories_table_names_the_students(clean_db):
    content = _categories_pdf(clean_db, "en", [f"{NAMES[i % len(NAMES)]} {i + 101}" for i in range(40)])

    text = _text(content)
    parts = text.count("Class Average")
    assert parts > 1
    assert text.count("Δέσποινα") == parts


def test_a_category_name_wider_than_the_page_is_still_exported(clean_db):
    content = _categories_pdf(clean_db, "en", ["x" * 400, "Homework"])

    assert _off_page(content) == []
