import { useCallback, useEffect, useMemo, useState, type FormEvent, type ChangeEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  RefreshCw,
  UserPlus,
  Shield as ShieldIcon,
  Save,
  XCircle,
  Edit3,
  Trash2,
  LockKeyhole,
  Users,
  AlertTriangle,
  UserCheck,
} from 'lucide-react';

import { useLanguage } from '@/LanguageContext';
import { useAuth } from '@/contexts/AuthContext';
import { adminUsersAPI } from '@/api/api';
import type { AccountRole, CreateUserPayload, UpdateUserPayload, UserAccount, UserRole } from '@/types';
import type { ToastState } from '@/features/operations/components/DevToolsPanel';
import { isPublishedDefaultPassword, unmetPasswordRequirements, type PasswordRequirementKey } from '@/utils/passwordPolicy';
import { getApiErrorCode, getErrorMessage } from '@/utils/errorMessage';

interface AdminUsersPanelProps {
  onToast: (toast: ToastState) => void;
}

// The roles an account can be created with.
const roleOptions: Array<{ value: UserRole; key: string }> = [
  { value: 'admin', key: 'controlPanel.roles.admin' },
  { value: 'teacher', key: 'controlPanel.roles.teacher' },
];
// What the Edit row can change a role to: the two roles, and "No role", which takes every role
// away (the account can sign in and nothing opens for it).
const editRoleOptions: Array<{ value: AccountRole; key: string }> = [
  ...roleOptions,
  { value: 'none', key: 'controlPanel.roles.none' },
];
const isOfferedRole = (role: string | undefined): role is AccountRole =>
  editRoleOptions.some((option) => option.value === role);

// What the Edit row holds. An account of an older database can carry a word that is not one
// of the three: the row shows it as it is and leaves it alone unless another one is chosen.
type EditDraft = Omit<UpdateUserPayload, 'role'> & { role?: string };

const initialCreateForm: CreateUserPayload = {
  email: '',
  password: '',
  full_name: '',
  role: 'teacher',
};

const AdminUsersPanel: React.FC<AdminUsersPanelProps> = ({ onToast }) => {
  const { t } = useLanguage();
  const { user, accessToken, updateUser } = useAuth();
  const navigate = useNavigate();
  const [users, setUsers] = useState<UserAccount[]>([]);
  const [loading, setLoading] = useState(false);
  const [accessDenied, setAccessDenied] = useState(false);
  const [createSubmitting, setCreateSubmitting] = useState(false);
  const [createForm, setCreateForm] = useState<CreateUserPayload>(initialCreateForm);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [editDraft, setEditDraft] = useState<EditDraft>({});
  const [resetId, setResetId] = useState<number | null>(null);
  const [resetPassword, setResetPassword] = useState('');
  // Self password change state
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [changingOwnPassword, setChangingOwnPassword] = useState(false);
  const [resetSubmitting, setResetSubmitting] = useState(false);
  const [updatingId, setUpdatingId] = useState<number | null>(null);
  const [deletingId, setDeletingId] = useState<number | null>(null);

  const sortedUsers = useMemo(() => {
    return [...users].sort((a, b) => {
      // Registrations awaiting approval first, then other inactive accounts, so they get seen
      const aPending = !a.is_active && !!a.registration_pending;
      const bPending = !b.is_active && !!b.registration_pending;
      if (aPending !== bPending) {
        return aPending ? -1 : 1;
      }
      if (a.is_active !== b.is_active) {
        return a.is_active ? 1 : -1;
      }
      if (a.role === b.role) {
        return a.email.localeCompare(b.email);
      }
      return a.role === 'admin' ? -1 : b.role === 'admin' ? 1 : a.role.localeCompare(b.role);
    });
  }, [users]);

  const loadUsers = useCallback(async () => {
    setLoading(true);
    setAccessDenied(false);
    try {
      // The role of an account is the one the server sends with it. This list used to replace
      // it with the first of the account's role rows, which is not its highest: an administrator
      // who got the role under Assign Role to User (role rows: teacher first, then admin) was
      // listed as "Teacher", and Edit followed by Save sent "teacher" and made it one.
      setUsers(await adminUsersAPI.list());
      setAccessDenied(false);
    } catch (error: unknown) {
      console.error('Failed to load users', error);
      // Refused (401, or 403 for an account that may not manage accounts): the panel then
      // shows what such an account gets, and no "could not load" on top of it.
      if (error && typeof error === 'object' && 'response' in error) {
        const axiosError = error as { response?: { status?: number } };
        if (axiosError.response?.status === 401 || axiosError.response?.status === 403) {
          setAccessDenied(true);
          return; // Don't show toast for auth errors
        }
      }
      onToast({ message: t('userLoadFailed'), type: 'error' });
    } finally {
      setLoading(false);
    }
  }, [onToast, t]);

  useEffect(() => {
    // Only load users if authenticated and admin, AND we have a valid token
    if (!user || !accessToken) {
      setAccessDenied(true);
      return;
    }
    if (user.role !== 'admin') {
      setAccessDenied(true);
      return;
    }
    setAccessDenied(false);
    void loadUsers();
  }, [loadUsers, user, accessToken]);

  const handleCreate = async (event: FormEvent) => {
    event.preventDefault();
    if (!createForm.email || !createForm.password) {
      onToast({ message: t('createUserValidation'), type: 'error' });
      return;
    }
    const createUnmet = unmetPasswordRequirements(createForm.password);
    if (createUnmet.length > 0) {
      onToast({ message: describeUnmet(createUnmet), type: 'error' });
      return;
    }
    if (!user || user.role !== 'admin') {
      onToast({ message: t('adminAccessRequired'), type: 'error' });
      return;
    }
    setCreateSubmitting(true);
    try {
      const payload: CreateUserPayload = {
        ...createForm,
        full_name: createForm.full_name?.trim() || undefined,
      };
      const newUser = await adminUsersAPI.create(payload);
      setUsers((prev: UserAccount[]) => [...prev, newUser]);
      setCreateForm(initialCreateForm);
      onToast({ message: t('createUserSuccess'), type: 'success' });
    } catch (error: unknown) {
      console.error('Create user failed', error);
      onToast({ message: t('createUserFailed'), type: 'error' });
    } finally {
      setCreateSubmitting(false);
    }
  };

  // The server's rule (utils/passwordPolicy). The meter counts the six requirements met; it used
  // to be its own score, which accepted passwords the server refused and asked for 12 characters.
  const ownUnmet = useMemo(() => unmetPasswordRequirements(newPassword), [newPassword]);
  const passwordStrength = newPassword ? 6 - ownUnmet.length : 0;
  const describeUnmet = (unmet: PasswordRequirementKey[]) =>
    `${t('passwordStillNeeds')}: ${unmet.map((key) => t(key)).join(', ')}`;
  // Two more refusals of /auth/change-password the form can see before sending (todo 89).
  const ownPublished = isPublishedDefaultPassword(newPassword);
  const ownSame = !!newPassword && newPassword === currentPassword;

  const handleChangeOwnPassword = async (e: FormEvent) => {
    e.preventDefault();
    if (!currentPassword || !newPassword) {
      onToast({ message: t('changeOwnPasswordValidation'), type: 'error' });
      return;
    }
    if (newPassword !== confirmPassword) {
      onToast({ message: t('changeOwnPasswordMismatch'), type: 'error' });
      return;
    }
    if (ownUnmet.length > 0) {
      onToast({ message: describeUnmet(ownUnmet), type: 'error' });
      return;
    }
    if (ownPublished) {
      onToast({ message: t('changeOwnPasswordPubliclyKnown'), type: 'error' });
      return;
    }
    if (ownSame) {
      onToast({ message: t('changeOwnPasswordSameAsCurrent'), type: 'error' });
      return;
    }
    setChangingOwnPassword(true);
    try {
      const response = await adminUsersAPI.changeOwnPassword(currentPassword, newPassword);

      // If backend returned a new access token, the axios interceptor will handle it
      // because we set it in the attachAuthHeader function which is called on every request
      if (response && 'access_token' in response && response.access_token) {
        console.warn('[Password Change] New access token received from backend');
      }

      // Refresh user profile to update password_change_required flag
      try {
        const updatedUser = await adminUsersAPI.getCurrentUser();
        if (updatedUser) {
          console.warn('[Password Change] User profile refreshed, password_change_required:', updatedUser.password_change_required);
          // Update the user in AuthContext (type is UserAccount)
          updateUser(updatedUser);
        }
      } catch (err) {
        console.warn('[Password Change] Failed to refresh user profile:', err);
      }

      onToast({ message: t('changeOwnPasswordSuccess'), type: 'success' });
      setCurrentPassword('');
      setNewPassword('');
      setConfirmPassword('');
      // Explicitly navigate to Power panel with a success indicator so the user sees confirmation
      try {
        navigate('/power?showControl=1&passwordChanged=1');
      } catch (err) {
        // If navigation fails for any reason, ignore - the toast is already shown
        console.warn('Navigation after password change failed', err);
      }
    } catch (err: unknown) {
      console.error('Failed to change own password', err);
      // The server's reason is in error.message of its answer (error_handlers.py); this used to
      // read detail/message, found neither and showed "Request failed with status code 400". A
      // wrong current password is said in the page's language; other reasons come in English.
      const errorMessage = getApiErrorCode(err) === 'AUTH_INVALID_CREDENTIALS'
        ? t('changeOwnPasswordWrongCurrent')
        : getErrorMessage(err, t('changeOwnPasswordFailed'));
      onToast({ message: errorMessage, type: 'error' });
    } finally {
      setChangingOwnPassword(false);
    }
  };

  const startEditing = (user: UserAccount) => {
    setEditingId(user.id);
    setEditDraft({
      full_name: user.full_name ?? '',
      role: user.role,
      is_active: user.is_active,
    });
  };

  const cancelEditing = () => {
    setEditingId(null);
    setEditDraft({});
  };

  const handleSaveEdit = async () => {
    if (!editingId) return;
    setUpdatingId(editingId);
    try {
      const payload: UpdateUserPayload = {
        full_name: (editDraft.full_name ?? '').trim() || null,
        is_active: editDraft.is_active,
      };
      // The role goes to the server only when another one was chosen. Sent unchanged, the
      // server rebuilt the account's roles for nothing, and refused a word it does not take.
      const current = users.find((account) => account.id === editingId)?.role;
      if (isOfferedRole(editDraft.role) && editDraft.role !== current) {
        payload.role = editDraft.role;
      }
      const updated = await adminUsersAPI.update(editingId, payload);
      setUsers((prev: UserAccount[]) => prev.map((u: UserAccount) => (u.id === updated.id ? updated : u)));
      onToast(activationToast(updated, t('updateUserSuccess')));
      cancelEditing();
    } catch (error: unknown) {
      console.error('Update user failed', error);
      onToast({ message: t('updateUserFailed'), type: 'error' });
    } finally {
      setUpdatingId(null);
    }
  };

  // After an update that activated the account: did the "you can sign in" email go out?
  const activationToast = (updated: UserAccount, fallback: string): ToastState => {
    const who = updated.full_name || updated.email;
    switch (updated.activation_email) {
      case 'sent':
        return { message: t('activationEmailSent', { email: updated.email }), type: 'success' };
      case 'failed':
        return { message: t('activationEmailFailed', { name: who, email: updated.email }), type: 'error' };
      case 'not_configured':
        return { message: t('activationEmailNotConfigured', { name: who, email: updated.email }), type: 'error' };
      default:
        return { message: fallback, type: 'success' };
    }
  };

  const handleApprove = async (target: UserAccount) => {
    setUpdatingId(target.id);
    try {
      const updated = await adminUsersAPI.update(target.id, { is_active: true });
      setUsers((prev: UserAccount[]) => prev.map((u: UserAccount) => (u.id === updated.id ? { ...u, ...updated } : u)));
      onToast(activationToast(updated, t('approveUserSuccess')));
    } catch (error: unknown) {
      console.error('Approve user failed', error);
      onToast({ message: t('updateUserFailed'), type: 'error' });
    } finally {
      setUpdatingId(null);
    }
  };

  // A self-registration awaiting approval. An account an admin deactivated is inactive but not
  // pending: it gets no Approve button (re-activate it with Edit).
  const isPending = (u: UserAccount) => !u.is_active && !!u.registration_pending;
  const pendingCount = users.filter(isPending).length;

  const handleDelete = async (user: UserAccount) => {
    if (!window.confirm(t('confirmDeleteUser'))) {
      return;
    }
    setDeletingId(user.id);
    try {
      await adminUsersAPI.delete(user.id);
      setUsers((prev: UserAccount[]) => prev.filter((item: UserAccount) => item.id !== user.id));
      onToast({ message: t('deleteUserSuccess'), type: 'success' });
    } catch (error: unknown) {
      console.error('Delete user failed', error);
      onToast({ message: t('deleteUserFailed'), type: 'error' });
    } finally {
      setDeletingId(null);
    }
  };

  const handleResetPassword = async () => {
    if (!resetId || !resetPassword) {
      onToast({ message: t('resetPasswordValidation'), type: 'error' });
      return;
    }
    const resetUnmet = unmetPasswordRequirements(resetPassword);
    if (resetUnmet.length > 0) {
      onToast({ message: describeUnmet(resetUnmet), type: 'error' });
      return;
    }
    setResetSubmitting(true);
    try {
      await adminUsersAPI.resetPassword(resetId, resetPassword);
      onToast({ message: t('resetPasswordSuccess'), type: 'success' });
      setResetPassword('');
      setResetId(null);
    } catch (error: unknown) {
      console.error('Reset password failed', error);
      onToast({ message: t('resetPasswordFailed'), type: 'error' });
    } finally {
      setResetSubmitting(false);
    }
  };

  const currentResetUser = resetId ? sortedUsers.find((user) => user.id === resetId) : null;

  // "Viewer" and "Guest" have a name in both languages too; an unknown role shows as it is.
  const roleLabel = (role: string) => {
    const key = `controlPanel.roles.${role}`;
    const label = t(key);
    return label && label !== key ? label : role;
  };

  const statusBadge = (account: UserAccount) => {
    const pending = isPending(account);
    const tone = account.is_active
      ? 'bg-green-100 text-green-700'
      : pending
        ? 'bg-amber-100 text-amber-800'
        : 'bg-gray-200 text-gray-600';
    return (
      <span
        className={`inline-flex items-center rounded-full px-2 py-0.5 text-xs font-semibold ${tone}`}
        data-testid={`user-status-${account.id}`}
      >
        {account.is_active ? t('active') : pending ? t('statusPendingApproval') : t('inactive')}
      </span>
    );
  };

  // The account's own password. Everybody who is signed in gets this card: until November
  // 2026 it stood behind the administrator check below, so a teacher had no page for a new
  // password and had to ask an administrator for a reset.
  const ownPasswordCard = (
    <section className="rounded-2xl border border-teal-200 dark:border-teal-700 bg-teal-50 dark:bg-teal-900/30 shadow-xs">
      <header className="flex items-center gap-3 border-b border-teal-100 dark:border-teal-800 px-4 py-3">
        <LockKeyhole className="text-teal-600 dark:text-teal-300" size={18} />
        <div>
          <p className="text-sm font-semibold text-teal-800 dark:text-teal-100">{t('changeOwnPasswordTitle')}</p>
          <p className="text-xs text-teal-600 dark:text-teal-300">{t('changeOwnPasswordSubtitle')}</p>
        </div>
      </header>
      <form onSubmit={handleChangeOwnPassword} className="grid gap-4 p-4 md:grid-cols-3">
        <label className="text-xs font-medium text-teal-900 dark:text-teal-100">
          {t('currentPassword')}
          <input
            type="password"
            name="currentPassword"
            autoComplete="current-password"
            value={currentPassword}
            onChange={(e) => setCurrentPassword(e.target.value)}
            className="mt-1 w-full rounded-md border border-teal-300 bg-white px-2 py-1.5 text-sm dark:bg-teal-950 dark:border-teal-700"
            required
          />
        </label>
        <label className="text-xs font-medium text-teal-900 dark:text-teal-100">
          {t('newPassword')}
          <input
            type="password"
            name="newPassword"
            autoComplete="new-password"
            value={newPassword}
            onChange={(e) => setNewPassword(e.target.value)}
            className="mt-1 w-full rounded-md border border-teal-300 bg-white px-2 py-1.5 text-sm dark:bg-teal-950 dark:border-teal-700"
            required
          />
          <div className="mt-1 flex items-center gap-2">
            <div className="h-2 flex-1 overflow-hidden rounded bg-teal-100 dark:bg-teal-800">
              <div
                className={`h-full transition-all ${
                  passwordStrength <= 2 ? 'bg-rose-500 w-1/6' :
                  passwordStrength === 3 ? 'bg-amber-500 w-2/5' :
                  passwordStrength === 4 ? 'bg-yellow-500 w-3/5' :
                  passwordStrength === 5 ? 'bg-lime-500 w-4/5' : 'bg-emerald-500 w-full'
                }`}
              />
            </div>
            <span className="text-[10px] font-medium text-teal-700 dark:text-teal-300">
              {t('passwordStrengthLabel')}: {passwordStrength}/6
            </span>
          </div>
        </label>
        <label className="text-xs font-medium text-teal-900 dark:text-teal-100">
          {t('confirmPassword')}
          <input
            type="password"
            name="confirmPassword"
            autoComplete="new-password"
            value={confirmPassword}
            onChange={(e) => setConfirmPassword(e.target.value)}
            className="mt-1 w-full rounded-md border border-teal-300 bg-white px-2 py-1.5 text-sm dark:bg-teal-950 dark:border-teal-700"
            required
          />
        </label>
        <div className="md:col-span-3 flex flex-wrap items-center gap-3">
          <button
            type="submit"
            disabled={changingOwnPassword || !currentPassword || !newPassword || ownUnmet.length > 0 || ownPublished || ownSame || newPassword !== confirmPassword}
            className="inline-flex items-center gap-1 rounded-md bg-teal-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            <Save size={14} /> {t('changeOwnPasswordButton')}
          </button>
          <button
            type="button"
            onClick={() => { setCurrentPassword(''); setNewPassword(''); setConfirmPassword(''); }}
            className="inline-flex items-center gap-1 rounded-md border border-teal-300 px-3 py-1.5 text-xs font-semibold text-teal-700 hover:bg-teal-100 dark:text-teal-200 dark:border-teal-600"
          >
            <XCircle size={14} /> {t('cancel')}
          </button>
        </div>

        {/* Validation feedback */}
        <div className="md:col-span-3 text-xs text-teal-700 dark:text-teal-300 space-y-1">
          {!currentPassword && <p>{t('bullet')} {t('fieldIsRequired', { field: t('currentPassword') })}</p>}
          {!newPassword && <p>{t('bullet')} {t('fieldIsRequired', { field: t('newPassword') })}</p>}
          {newPassword && ownUnmet.length > 0 && (
            <p data-testid="own-password-unmet">{t('bullet')} {describeUnmet(ownUnmet)}</p>
          )}
          {ownPublished && <p data-testid="own-password-published">{t('bullet')} {t('changeOwnPasswordPubliclyKnown')}</p>}
          {ownSame && <p data-testid="own-password-same">{t('bullet')} {t('changeOwnPasswordSameAsCurrent')}</p>}
          {newPassword && confirmPassword && newPassword !== confirmPassword && <p>{t('bullet')} {t('changeOwnPasswordMismatch')}</p>}
          <p className="text-[11px] text-teal-600 dark:text-teal-400">{t('changeOwnPasswordHint')}</p>
        </div>
      </form>
    </section>
  );

  if (!user || !accessToken) {
    return (
      <div className="rounded-2xl border border-amber-200 dark:border-amber-800 bg-amber-50 dark:bg-amber-900/20 p-6">
        <div className="flex items-start gap-3">
          <AlertTriangle className="mt-0.5 h-5 w-5 shrink-0 text-amber-600 dark:text-amber-400" />
          <div className="flex-1">
            <h3 className="text-sm font-semibold text-amber-900 dark:text-amber-100">
              {t('accessDeniedTitle')}
            </h3>
            <p className="mt-1 text-sm text-amber-700 dark:text-amber-300">
              {t('accessDeniedMessage')}
            </p>
          </div>
        </div>
      </div>
    );
  }

  if (user.role !== 'admin' || accessDenied) {
    // Signed in, and not an administrator (or one the server refuses the list of accounts).
    // Asked of the account itself and not only of the state the effect above sets: for the
    // moment before the effect ran, a teacher was shown the administrator's forms.
    return (
      <div className="space-y-6">
        {ownPasswordCard}
        <p
          data-testid="accounts-admin-only"
          className="rounded-xl border border-gray-200 bg-gray-50 px-4 py-3 text-sm text-gray-700 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-200"
        >
          {t('accountsAdminOnlyNote')}
        </p>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      {ownPasswordCard}
      <section className="rounded-2xl border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-900 shadow-xs">
        <header className="flex flex-wrap items-center justify-between gap-3 border-b border-gray-200 dark:border-gray-800 px-4 py-3">
          <div className="flex items-center gap-2 text-gray-800 dark:text-gray-100">
            <ShieldIcon size={18} />
            <div>
              <p className="text-sm font-semibold">{t('administratorUsersHeading')}</p>
              <p className="text-xs text-gray-500 dark:text-gray-400">{t('administratorUsersDescription')}</p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => void loadUsers()}
            className="inline-flex items-center gap-2 rounded-md border border-indigo-200 px-3 py-1.5 text-sm font-medium text-indigo-600 hover:bg-indigo-50 disabled:opacity-50"
            disabled={loading}
          >
            <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
            {loading ? t('loading') : t('refreshUsers')}
          </button>
        </header>

        {pendingCount > 0 && (
          <div
            className="flex items-start gap-2 border-b border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-800 dark:border-amber-800 dark:bg-amber-900/20 dark:text-amber-200"
            data-testid="pending-users-notice"
          >
            <AlertTriangle size={16} className="mt-0.5 shrink-0" />
            <p>{t('pendingApprovalNotice', { count: pendingCount })}</p>
          </div>
        )}

        <div className="overflow-x-auto">
          <table className="min-w-full divide-y divide-gray-200 dark:divide-gray-800 text-sm">
            <thead className="bg-gray-50 dark:bg-gray-800">
              <tr>
                <th className="px-3 py-3 text-left font-medium text-gray-600 dark:text-gray-300">{t('userName')}</th>
                <th className="hidden sm:table-cell px-3 py-3 text-left font-medium text-gray-600 dark:text-gray-300">{t('userEmail')}</th>
                <th className="px-3 py-3 text-left font-medium text-gray-600 dark:text-gray-300">{t('userRole')}</th>
                <th className="hidden sm:table-cell px-3 py-3 text-left font-medium text-gray-600 dark:text-gray-300">{t('userStatus')}</th>
                <th className="px-3 py-3 text-right font-medium text-gray-600 dark:text-gray-300">{t('userActions')}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-200 dark:divide-gray-800 bg-white dark:bg-gray-900">
              {sortedUsers.length === 0 && !loading && (
                <tr>
                  <td colSpan={5} className="px-4 py-6 text-center text-sm text-gray-500 dark:text-gray-400">
                    {t('noUsersFound')}
                  </td>
                </tr>
              )}
              {sortedUsers.map((user) => (
                <tr key={user.id} className="hover:bg-gray-50/70 dark:hover:bg-gray-800/50">
                  <td className="px-3 py-3">
                    {editingId === user.id ? (
                      <input
                        type="text"
                        className="w-full rounded-md border border-gray-300 px-2 py-1 text-sm dark:bg-gray-800"
                        value={editDraft.full_name ?? ''}
                        onChange={(event: ChangeEvent<HTMLInputElement>) => setEditDraft((draft: EditDraft) => ({ ...draft, full_name: event.target.value }))}
                        placeholder={t('fullNamePlaceholder')}
                      />
                    ) : (
                      <div>
                        <p className="font-semibold text-gray-900 dark:text-gray-100">{user.full_name || t('nameNotProvided')}</p>
                        <p className="text-xs text-gray-500 dark:text-gray-400">{t('idLabel', { id: user.id })}</p>
                      </div>
                    )}
                  </td>
                  <td className="hidden sm:table-cell px-3 py-3">
                    <p className="font-mono text-sm text-gray-800 dark:text-gray-100 truncate max-w-[160px]">{user.email}</p>
                  </td>
                  <td className="px-3 py-3">
                    {editingId === user.id ? (
                      <select
                        className="w-full rounded-md border border-gray-300 px-2 py-1 text-sm dark:bg-gray-800"
                        value={editDraft.role ?? user.role}
                        aria-label={t('userRole')}
                        data-testid={`edit-role-${user.id}`}
                        onChange={(event: ChangeEvent<HTMLSelectElement>) =>
                          setEditDraft((draft: EditDraft) => ({ ...draft, role: event.target.value }))
                        }
                      >
                        {/* A word this panel does not give is shown as the account has it;
                            without this entry the box showed "Administrator" for it. */}
                        {!isOfferedRole(user.role) && (
                          <option value={user.role}>{roleLabel(user.role)}</option>
                        )}
                        {editRoleOptions.map((option) => (
                          <option key={option.value} value={option.value}>
                            {t(option.key)}
                          </option>
                        ))}
                      </select>
                    ) : (
                      <span
                        className="inline-flex items-center rounded-full bg-indigo-50 px-2 py-0.5 text-xs font-semibold text-indigo-600 capitalize"
                        data-testid={`user-role-${user.id}`}
                      >
                        {roleLabel(user.role)}
                      </span>
                    )}
                  </td>
                  <td className="hidden sm:table-cell px-3 py-3">
                    {editingId === user.id ? (
                      <label className="inline-flex items-center gap-2 text-sm text-gray-700 dark:text-gray-200">
                        <input
                          type="checkbox"
                          checked={!!editDraft.is_active}
                          onChange={(event: ChangeEvent<HTMLInputElement>) =>
                            setEditDraft((draft: EditDraft) => ({ ...draft, is_active: event.target.checked }))
                          }
                        />
                        {t('isActiveLabel')}
                      </label>
                    ) : (
                      statusBadge(user)
                    )}
                  </td>
                  <td className="px-3 py-3 text-right">
                    {editingId === user.id ? (
                      <div className="flex justify-end gap-2">
                        <button
                          type="button"
                          onClick={handleSaveEdit}
                          className="inline-flex items-center gap-1 rounded-md bg-emerald-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-60"
                          disabled={updatingId === user.id}
                        >
                          <Save size={14} /> {t('save')}
                        </button>
                        <button
                          type="button"
                          onClick={cancelEditing}
                          className="inline-flex items-center gap-1 rounded-md border border-gray-300 px-3 py-1.5 text-xs font-semibold text-gray-700 hover:bg-gray-50"
                        >
                          <XCircle size={14} /> {t('cancel')}
                        </button>
                      </div>
                    ) : (
                      <div className="flex flex-wrap justify-end gap-2">
                        {isPending(user) && (
                          <button
                            type="button"
                            onClick={() => void handleApprove(user)}
                            className="inline-flex items-center gap-1 rounded-md bg-emerald-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-60"
                            disabled={updatingId === user.id}
                            data-testid={`approve-user-${user.id}`}
                          >
                            <UserCheck size={14} /> {t('approveUser')}
                          </button>
                        )}
                        <button
                          type="button"
                          onClick={() => startEditing(user)}
                          className="inline-flex items-center gap-1 rounded-md border border-indigo-200 px-3 py-1.5 text-xs font-semibold text-indigo-600 hover:bg-indigo-50"
                        >
                          <Edit3 size={14} /> {t('edit')}
                        </button>
                        <button
                          type="button"
                          onClick={() => {
                            setResetId((prev: number | null) => (prev === user.id ? null : user.id));
                            setResetPassword('');
                          }}
                          className="inline-flex items-center gap-1 rounded-md border border-amber-200 px-3 py-1.5 text-xs font-semibold text-amber-600 hover:bg-amber-50"
                        >
                          <LockKeyhole size={14} /> {t('resetPassword')}
                        </button>
                        <button
                          type="button"
                          onClick={() => handleDelete(user)}
                          className="inline-flex items-center gap-1 rounded-md border border-rose-200 px-3 py-1.5 text-xs font-semibold text-rose-600 hover:bg-rose-50 disabled:opacity-60"
                          disabled={deletingId === user.id}
                        >
                          <Trash2 size={14} /> {t('delete')}
                        </button>
                      </div>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {currentResetUser && (
          <div className="border-t border-gray-200 dark:border-gray-800 bg-gray-50/70 dark:bg-gray-900/60 px-4 py-4">
            <div className="flex flex-wrap items-center gap-3">
              <LockKeyhole size={18} className="text-amber-500" />
              <div className="flex-1">
                <p className="text-sm font-semibold text-gray-800 dark:text-gray-100">
                  {t('controlPanel.resetPasswordFor', { name: currentResetUser.full_name || currentResetUser.email })}
                </p>
                <p className="text-xs text-gray-500 dark:text-gray-400">{t('resetPasswordHint')}</p>
              </div>
              <input
                type="password"
                name="resetPassword"
                autoComplete="new-password"
                value={resetPassword}
                onChange={(event) => setResetPassword(event.target.value)}
                placeholder={t('newPasswordPlaceholder') as string}
                className="flex-1 rounded-md border border-gray-300 px-3 py-1.5 text-sm dark:bg-gray-800"
              />
              <button
                type="button"
                onClick={handleResetPassword}
                className="inline-flex items-center gap-1 rounded-md bg-amber-500 px-3 py-1.5 text-xs font-semibold text-white hover:bg-amber-600 disabled:opacity-60"
                disabled={resetSubmitting}
              >
                <Save size={14} /> {t('applyReset')}
              </button>
              <button
                type="button"
                onClick={() => {
                  setResetId(null);
                  setResetPassword('');
                }}
                className="inline-flex items-center gap-1 rounded-md border border-gray-300 px-3 py-1.5 text-xs font-semibold text-gray-600 hover:bg-gray-100"
              >
                <XCircle size={14} /> {t('cancel')}
              </button>
            </div>
          </div>
        )}
      </section>

      <section className="rounded-2xl border border-dashed border-indigo-200 bg-indigo-50/60 p-5 shadow-inner dark:border-indigo-700 dark:bg-indigo-900/30">
        <header className="mb-4 flex items-center gap-3 text-indigo-900 dark:text-indigo-100">
          <UserPlus />
          <div>
            <p className="text-sm font-semibold">{t('createUserTitle')}</p>
            <p className="text-xs text-indigo-600 dark:text-indigo-200">{t('createUserSubtitle')}</p>
          </div>
        </header>

        <form onSubmit={handleCreate} className="grid grid-cols-1 gap-4 md:grid-cols-2">
          <label className="text-sm text-gray-700 dark:text-gray-200">
            {t('userEmail')}
            <input
              type="email"
              className="mt-1 w-full rounded-md border border-gray-300 px-3 py-2 text-sm dark:bg-white"
              value={createForm.email}
              onChange={(event: ChangeEvent<HTMLInputElement>) => setCreateForm((prev: CreateUserPayload) => ({ ...prev, email: event.target.value }))}
              required
            />
          </label>

          <label className="text-sm text-gray-700 dark:text-gray-200">
            {t('password')}
            <input
              type="password"
              name="createUserPassword"
              autoComplete="new-password"
              className="mt-1 w-full rounded-md border border-gray-300 px-3 py-2 text-sm"
              value={createForm.password}
              onChange={(event: ChangeEvent<HTMLInputElement>) => setCreateForm((prev: CreateUserPayload) => ({ ...prev, password: event.target.value }))}
              required
            />
          </label>

          <label className="text-sm text-gray-700 dark:text-gray-200">
            {t('userName')}
            <input
              type="text"
              className="mt-1 w-full rounded-md border border-gray-300 px-3 py-2 text-sm"
              value={createForm.full_name ?? ''}
              onChange={(event: ChangeEvent<HTMLInputElement>) => setCreateForm((prev: CreateUserPayload) => ({ ...prev, full_name: event.target.value }))}
            />
          </label>

          <label className="text-sm text-gray-700 dark:text-gray-200">
            {t('userRole')}
            <select
              data-testid="create-role"
              className="mt-1 w-full rounded-md border border-gray-300 px-3 py-2 text-sm"
              value={createForm.role}
              onChange={(event) =>
                setCreateForm((prev: CreateUserPayload) => ({ ...prev, role: event.target.value as UserRole }))
              }
            >
              {roleOptions.map((option) => (
                <option key={option.value} value={option.value}>
                  {t(option.key)}
                </option>
              ))}
            </select>
          </label>

          <div className="md:col-span-2">
            <button
              type="submit"
              className="inline-flex items-center gap-2 rounded-md bg-indigo-600 px-4 py-2 text-sm font-semibold text-white shadow-sm hover:bg-indigo-700 disabled:opacity-60"
              disabled={createSubmitting}
            >
              <Users size={16} />
              {createSubmitting ? t('loading') : t('createUserButton')}
            </button>
          </div>
        </form>
      </section>
    </div>
  );
};

export default AdminUsersPanel;
