import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, describe, expect, it, vi } from 'vitest';

// Plan todo 88 (2026-12-01): while an administrator's password change is pending, the server refuses
// every Control API request, and the page showed only "Request failed with status code 403". The
// panel now says why, with a button that opens the form.

const auth = vi.hoisted(() => ({ pending: true }));

vi.mock('@/contexts/AuthContext', () => ({
  useAuth: () => ({
    user: { id: 1, email: 'admin@example.com', role: 'admin', password_change_required: auth.pending },
  }),
}));
vi.mock('../../LanguageContext', () => ({
  useLanguage: () => ({ t: (key: string) => key, language: 'en' }),
}));
vi.mock('@/contexts/DateTimeSettingsContext', () => ({
  useDateTimeFormatter: () => ({ formatTime: () => '' }),
}));
vi.mock('../ControlPanel/useControlPanelData', () => ({
  useControlPanelData: () => ({
    status: null,
    diagnostics: [],
    ports: [],
    environment: null,
    logs: [],
    loading: false,
    tabLoading: {},
    tabUpdatedAt: {},
    operationStatus: null,
    uptime: 0,
    fetchDiagnostics: vi.fn(),
    fetchPorts: vi.fn(),
    fetchEnvironment: vi.fn(),
    fetchLogs: vi.fn(),
    runOperation: vi.fn(),
    runOperationPath: vi.fn(),
  }),
}));
// The panels themselves are not under test.
vi.mock('@/features/operations/components/DevToolsPanel', () => ({ default: () => null }));
vi.mock('@/components/admin/AdminUsersPanel', () => ({ default: () => <div data-testid="admin-users-panel" /> }));
vi.mock('@/components/admin/RBACPanel', () => ({ RBACPanel: () => null }));
vi.mock('@/components/admin/AuditLogPanel', () => ({ default: () => null }));
vi.mock('../ControlPanel/UpdatesPanel', () => ({ default: () => null }));
vi.mock('../ControlPanel/RateLimitAdjuster', () => ({ default: () => null }));
vi.mock('../ControlPanel/DatabasePanel', () => ({ default: () => null }));
vi.mock('@/features/semesterArchive/SemesterArchivePage', () => ({ default: () => null }));
vi.mock('@/features/export-admin/components/EmailSettingsPanel', () => ({ default: () => null }));
vi.mock('@/pages/admin/ImportExportPage', () => ({ default: () => null }));

import ControlPanel from '../ControlPanel';

describe('Control Panel while the password change is pending', () => {
  beforeEach(() => {
    window.location.hash = '';
  });

  it('says why its requests are refused, on any tab', () => {
    auth.pending = true;
    render(<ControlPanel initialTab="updates" />);

    expect(screen.getByRole('alert')).toHaveTextContent('controlPanel.passwordChangeRequiredNotice');
  });

  it('opens the password form with one button', async () => {
    auth.pending = true;
    const user = userEvent.setup();
    render(<ControlPanel initialTab="updates" />);
    expect(screen.queryByTestId('admin-users-panel')).not.toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'controlPanel.passwordChangeRequiredButton' }));

    expect(screen.getByTestId('admin-users-panel')).toBeInTheDocument();
  });

  it('shows no notice once the password is changed', () => {
    auth.pending = false;
    render(<ControlPanel initialTab="updates" />);

    expect(screen.queryByText('controlPanel.passwordChangeRequiredNotice')).not.toBeInTheDocument();
  });
});
