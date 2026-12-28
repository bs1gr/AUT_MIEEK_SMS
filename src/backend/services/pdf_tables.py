"""Table rows that are too tall for one PDF page.

ReportLab cannot break a table between pages in the middle of a row, so a long note stops the whole
export with a LayoutError. Its own ``splitInRow`` draws pages of repeated headings when the table
also repeats its heading row. A tall row is cut into several rows here, before the table is made.
"""

from typing import Any, List

from reportlab.platypus import Flowable

# The share of the page's height one piece of a row may take: it then fits under a title and headings.
_TALLEST_SHARE = 0.6
# What ReportLab keeps free on the left and right of a cell unless a table says otherwise.
_CELL_PADDING = 6.0


def _pieces(cell: Any, width: float, height: float) -> List[Any]:
    """A cell's flowable as parts no taller than ``height``, in order."""
    parts: List[Any] = []
    while isinstance(cell, Flowable):
        if cell.wrap(width, height)[1] <= height:
            break
        split = cell.split(width, height)
        if len(split) < 2:
            break
        parts.append(split[0])
        cell = split[1]
    return [*parts, cell]


def split_tall_row(
    cells: List[Any], column_widths: List[float], page_height: float, padding: float = _CELL_PADDING
) -> List[List[Any]]:
    """The row as it is, or as several rows that carry on each long cell; the others stay empty."""
    height = page_height * _TALLEST_SHARE
    columns = [_pieces(cell, width - 2 * padding, height) for cell, width in zip(cells, column_widths)]
    count = max((len(parts) for parts in columns), default=1)
    return [[parts[index] if index < len(parts) else "" for parts in columns] for index in range(count)]
