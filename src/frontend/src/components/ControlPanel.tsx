import { useState, useEffect, useCallback } from 'react';
import {
  Settings,
  AlertTriangle,
  CheckCircle,
  XCircle,
  RefreshCw,
  Terminal,
  Package,
  Container,
  FileText,
  Trash2,
  Cpu,
  Server,
  Shield,
  Download,
  Activity,
  ChevronDown,
} from 'lucide-react';
import { useLanguage } from '../LanguageContext';
import Toast from './ui/Toast';
import DevToolsPanel, { type ToastState } from '@/features/operations/components/DevToolsPanel';
import AdminUsersPanel from '@/components/admin/AdminUsersPanel';
import { RBACPanel } from '@/components/admin/RBACPanel';
import AuditLogPanel from '@/components/admin/AuditLogPanel';
import { useAuth } from '@/contexts/AuthContext';
import { useDateTimeFormatter } from '@/contexts/DateTimeSettingsContext';
import UpdatesPanel from './ControlPanel/UpdatesPanel';
import RateLimitAdjuster from './ControlPanel/RateLimitAdjuster';
import DatabasePanel from './ControlPanel/DatabasePanel';
import { CONTROL_API_BASE } from '@/api/api';
import SemesterArchivePage from '@/features/semesterArchive/SemesterArchivePage';
import EmailSettingsPanel from '@/features/export-admin/components/EmailSettingsPanel';
import ImportExportPage from '@/pages/admin/ImportExportPage';
import { useControlPanelData } from './ControlPanel/useControlPanelData';

/**
 * Control Panel Component
 *
 * Comprehensive system management and monitoring dashboard with the following capabilities:
 *
 * Dashboard Tab:
 * - Real-time system status monitoring (Backend, Frontend, Docker, Database)
 * - Service health indicators with color-coded status
 * - Uptime tracking and system metrics
 * - Quick actions for service management (Restart/Stop)
 *
 * Operations Tab:
 * - Frontend/Backend dependency installation
 * - Docker image building and volume management
 * - System cleanup and maintenance operations
 * - Obsolete file removal
 * - Docker data volume updates with optional migration
 *
 * Diagnostics Tab:
 * - Comprehensive system health checks
 * - Dependency verification (Node.js, Python, Docker)
 * - Configuration validation
 * - API endpoint testing
 * - Detailed diagnostic reports with pass/fail status
 *
 * Ports Tab:
 * - Network port monitoring
 * - Port availability checking
 * - Process identification for occupied ports
 * - Port conflict detection
 *
 * Logs Tab:
 * - Backend log viewing with real-time updates
 * - Log level filtering (Info, Warning, Error)
 * - Timestamp tracking
 * - Log refresh and clearing
 *
 * Environment Tab:
 * - System information display
 * - Python/Node version details
 * - Working directory and path information
 * - Environment variables overview
 *
 * Note: Some operations (like file cleanup) are only available when the backend
 * runs directly on the host, not inside Docker containers.
 */

// Canonical unified Control API base (backend mounts control router without /api/v1 prefix)
const CONTROL_API = CONTROL_API_BASE.replace(/\/$/, '');

interface ControlPanelProps {
  showTitle?: boolean;
  variant?: 'full' | 'embedded';
  initialTab?: string;
}

function urlRequestsUserManagement(): boolean {
  try {
    const hashQuery = window.location.hash.split('?')[1] ?? '';
    return (
      new URLSearchParams(hashQuery).get('showUsers') === '1' ||
      new URLSearchParams(window.location.search).get('showUsers') === '1'
    );
  } catch {
    return false;
  }
}

/** ?tab=updates (e.g. #/power?showControl=1&tab=updates from the new-release banner's Install) opens that tab. */
function urlRequestedTab(): string | null {
  try {
    return new URLSearchParams(window.location.hash.split('?')[1] ?? '').get('tab');
  } catch {
    return null;
  }
}

const ControlPanel: React.FC<ControlPanelProps> = ({ showTitle = true, variant = 'full', initialTab }) => {
  const { user } = useAuth();
  const { t } = useLanguage();
  const [activeTab, setActiveTab] = useState<string>(
    () => initialTab || urlRequestedTab() || (variant === 'embedded' || urlRequestsUserManagement() ? 'maintenance' : 'operations')
  );
  const [showRuntimeDetails, setShowRuntimeDetails] = useState<boolean>(false);
  // Maintenance panel collapse states (closed by default)
  // ?showUsers=1 (e.g. from a pending-registration notification) opens User Management
  const [expandAdminUsers, setExpandAdminUsers] = useState<boolean>(urlRequestsUserManagement);
  useEffect(() => {
    const onHashChange = () => {
      const tab = urlRequestedTab();
      if (tab) setActiveTab(tab);
      if (urlRequestsUserManagement()) {
        setActiveTab('maintenance');
        setExpandAdminUsers(true);
      }
    };
    window.addEventListener('hashchange', onHashChange);
    return () => window.removeEventListener('hashchange', onHashChange);
  }, []);
  const [expandRBAC, setExpandRBAC] = useState<boolean>(false);
  const [expandAuditLog, setExpandAuditLog] = useState<boolean>(false);
  const [expandEmailConfig, setExpandEmailConfig] = useState<boolean>(false);
  const [expandImportExport, setExpandImportExport] = useState<boolean>(false);
  const [expandDevTools, setExpandDevTools] = useState<boolean>(false);
  const [expandDatabase, setExpandDatabase] = useState<boolean>(false);
  const [toast, setToast] = useState<ToastState | null>(null);
  const { formatTime } = useDateTimeFormatter();

  // Control-API data layer (cache, per-tab fetchers, status auto-refresh +
  // uptime ticker, operation runners) lives in useControlPanelData.
  const {
    status,
    diagnostics,
    ports,
    environment,
    logs,
    loading,
    tabLoading,
    tabUpdatedAt,
    operationStatus,
    uptime,
    fetchDiagnostics,
    fetchPorts,
    fetchEnvironment,
    fetchLogs,
    runOperation,
    runOperationPath,
  } = useControlPanelData({ t });

  const handleToast = useCallback((state: ToastState) => {
    setToast(state);
  }, []);

  useEffect(() => {
    if (!toast) {
      return undefined;
    }
    const timeout = window.setTimeout(() => setToast(null), 5000);
    return () => window.clearTimeout(timeout);
  }, [toast]);

  // Tab change effects
  useEffect(() => {
    if (activeTab === 'diagnostics' && diagnostics.length === 0) {
      fetchDiagnostics();
    }
    if (activeTab === 'ports' && ports.length === 0) {
      fetchPorts();
    }
    if (activeTab === 'logs' && logs.length === 0) {
      fetchLogs();
    }
    if (activeTab === 'environment' && !environment) {
      fetchEnvironment();
    }
  }, [
    activeTab,
    diagnostics.length,
    ports.length,
    logs.length,
    environment,
    fetchDiagnostics,
    fetchPorts,
    fetchLogs,
    fetchEnvironment,
  ]);

  // Removed unused getStatusBadge for linter compliance

  const getDiagnosticIcon = (status: string): React.ReactNode => {
    switch (status) {
      case 'ok':
        return <CheckCircle className="text-green-500" size={20} />;
      case 'warning':
        return <AlertTriangle className="text-yellow-700 dark:text-yellow-500" size={20} />;
      case 'error':
        return <XCircle className="text-red-500" size={20} />;
      default:
        return null;
    }
  };

  const isEmbedded = variant === 'embedded';
  // Embedded (the System page): a white card in either theme, like the page's other cards. In the
  // dark theme its text turned light on the white card and its tabs' dark: colours landed on it;
  // light-island keeps dark: variants out of it (index.css; plan todo 66).
  const containerClass = isEmbedded
    ? 'light-island w-full overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-xl text-slate-900'
    : 'min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-gray-100';
  const cardBaseClass = isEmbedded
    ? 'rounded-2xl border border-slate-200 bg-white shadow-xs'
    : 'bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg';
  const headerClass = isEmbedded
    ? 'px-6 py-5 border-b border-slate-100 bg-white'
    : 'bg-white dark:bg-gray-800 border-b border-gray-200 dark:border-gray-700 px-6 py-4';
  const modeBannerClass = isEmbedded
    ? 'mt-4 px-4 py-3 rounded-xl border border-indigo-100 bg-indigo-50 flex items-start gap-3 text-indigo-900'
    : 'mt-4 px-4 py-3 bg-blue-50 dark:bg-blue-900/20 border border-blue-200 dark:border-blue-700/50 rounded-lg flex items-center gap-3';
  const tabBarWrapperClass = isEmbedded
    ? 'px-6 pt-4 border-b border-slate-100 bg-white'
    : 'bg-white dark:bg-gray-800 border-b border-gray-200 dark:border-gray-700';
  const tabNavContainerClass = isEmbedded ? 'px-0' : 'px-6';
  const tabListClass = isEmbedded ? 'flex flex-wrap gap-2' : 'flex gap-1';
  const tabButtonClass = (tabId: string) => (
    isEmbedded
      ? `inline-flex items-center gap-2 rounded-full px-4 py-2 text-sm font-semibold transition focus:outline-hidden focus:ring-2 focus:ring-indigo-500 ${
          activeTab === tabId
            ? 'bg-indigo-600 text-white shadow-xs'
            : 'border border-slate-200 text-slate-600 hover:text-slate-900 hover:bg-slate-50'
        }`
      : `flex items-center gap-2 px-4 py-3 border-b-2 transition-colors ${
          activeTab === tabId
            ? 'border-indigo-500 text-indigo-600 dark:text-indigo-400 bg-gray-50 dark:bg-gray-900/50'
            : 'border-transparent text-gray-600 dark:text-gray-400 hover:text-gray-900 dark:hover:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700/50'
        }`
  );
  const mainClass = isEmbedded ? 'space-y-6 px-6 py-6 bg-white' : 'p-6 max-w-7xl mx-auto';

  return (
    <div className={containerClass}>
      {toast && <Toast message={toast.message} type={toast.type} onClose={() => setToast(null)} />}
      {/* Header */}
      <header className={headerClass}>
        <div className={isEmbedded ? 'flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between' : 'flex items-center justify-between'}>
          <div className="flex items-center gap-3">
            {showTitle ? (
              <>
                <Settings className="text-slate-900" size={isEmbedded ? 26 : 28} />
                <div>
                  <h1 className="text-xl font-bold text-slate-900">{t('title')}</h1>
                  <p className="text-sm text-slate-500">{t('subtitle')}</p>
                </div>
              </>
            ) : (
              <Settings className="text-slate-900" size={24} aria-hidden="true" />
            )}
          </div>

          <div className={isEmbedded ? 'flex flex-col gap-3 sm:flex-row sm:items-center sm:gap-4' : 'flex items-center gap-3'}>
            {uptime && (
              <div className={isEmbedded ? 'flex items-center gap-2 text-xs text-slate-500' : 'flex items-center gap-2 text-xs text-gray-500 dark:text-gray-300'}>
                <span className="font-semibold">{t('uptime') || 'Uptime'}:</span>
                <span className="font-mono text-slate-700">{uptime}</span>
              </div>
            )}

            {operationStatus && (
              <div className={
                isEmbedded
                  ? `inline-flex items-center rounded-full px-4 py-1.5 text-xs font-semibold ${
                      operationStatus.type === 'success' ? 'bg-emerald-50 text-emerald-700 border border-emerald-200' :
                      operationStatus.type === 'error' ? 'bg-rose-50 text-rose-700 border border-rose-200' :
                      operationStatus.type === 'warning' ? 'bg-amber-50 text-amber-700 border border-amber-200' :
                      'bg-slate-50 text-slate-700 border border-slate-200'
                    }`
                  : `px-4 py-2 rounded-lg border ${
                      operationStatus.type === 'success' ? 'bg-green-50 dark:bg-green-900/30 border-green-300 dark:border-green-700 text-green-700 dark:text-green-400' :
                      operationStatus.type === 'error' ? 'bg-red-50 dark:bg-red-900/30 border-red-300 dark:border-red-700 text-red-700 dark:text-red-400' :
                      operationStatus.type === 'warning' ? 'bg-yellow-50 dark:bg-yellow-900/30 border-yellow-300 dark:border-yellow-700 text-yellow-700 dark:text-yellow-400' :
                      'bg-blue-50 dark:bg-blue-900/30 border-blue-300 dark:border-blue-700 text-blue-700 dark:text-blue-400'
                    }`
              }>
                {operationStatus.message}
              </div>
            )}
          </div>
        </div>

        {environment?.environment_mode === 'docker' && (
          <div className={modeBannerClass}>
            <Container size={20} className={isEmbedded ? 'text-indigo-500' : 'text-blue-700 dark:text-blue-400'} />
            <div className="flex-1">
              <p className={isEmbedded ? 'text-sm font-semibold text-indigo-900' : 'text-sm font-semibold text-blue-800 dark:text-blue-300'}>
                {t('runningIn')}: {t('dockerContainer')}
              </p>
              <p className={isEmbedded ? 'text-xs text-indigo-700 mt-1' : 'text-xs text-blue-700 dark:text-blue-400 mt-1'}>
                {t('nativeOpsHidden')}
              </p>
            </div>
          </div>
        )}

        {/* Until then the server refuses this account, which showed as a bare "403" (todo 88). */}
        {Boolean(user?.password_change_required) && (
          <div
            role="alert"
            className={
              isEmbedded
                ? 'mt-4 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-amber-300 bg-amber-50 px-4 py-3'
                : 'mt-4 flex flex-wrap items-center justify-between gap-3 rounded-lg border border-yellow-300 dark:border-yellow-700 bg-yellow-50 dark:bg-yellow-900/30 px-4 py-3'
            }
          >
            <p className={isEmbedded ? 'text-sm font-semibold text-amber-900' : 'text-sm font-semibold text-yellow-900 dark:text-yellow-200'}>
              {t('controlPanel.passwordChangeRequiredNotice')}
            </p>
            <button
              type="button"
              onClick={() => {
                setActiveTab('maintenance');
                setExpandAdminUsers(true);
              }}
              className="rounded-full bg-amber-800 px-4 py-1.5 text-sm font-semibold text-white hover:bg-amber-900"
            >
              {t('controlPanel.passwordChangeRequiredButton')}
            </button>
          </div>
        )}
      </header>

      {/* Tabs */}
      <div className={tabBarWrapperClass}>
        <div className={tabNavContainerClass}>
          <nav className={tabListClass}>
            {[
              { id: 'operations', label: t('operations'), icon: Terminal },
              { id: 'updates', label: t('updates') || 'Updates', icon: Download },
              { id: 'diagnostics', label: t('diagnostics') || 'Diagnostics', icon: AlertTriangle },
              { id: 'ports', label: t('ports') || 'Ports', icon: Server },
              { id: 'logs', label: t('logs') || 'Logs', icon: FileText },
              { id: 'environment', label: t('environment') || 'Environment', icon: Cpu },
              ...(user?.role === 'admin' ? [{ id: 'rate-limits', label: t('rateLimitsLabel') || 'Rate Limits', icon: Activity }] : []),
              { id: 'maintenance', label: t('maintenance') || 'Maintenance', icon: Shield }
            ].map((tab) => {
              const Icon = tab.icon;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={tabButtonClass(tab.id)}
                >
                  <Icon size={18} />
                  {tab.label}
                </button>
              );
            })}
          </nav>
        </div>
      </div>

      {/* Content */}
      <main className={mainClass}>
        {/* Dashboard tab removed as redundant */}

        {/* Operations Tab */}
        {activeTab === 'operations' && (
          <div className="space-y-6">
            {environment?.environment_mode === 'docker' && (
              <div className={`${isEmbedded ? 'rounded-2xl border border-indigo-100 bg-linear-to-r/srgb from-indigo-50 to-blue-50 text-slate-700' : 'bg-linear-to-r/srgb from-blue-900/20 to-indigo-900/20 border border-blue-200 dark:border-blue-700/50 rounded-lg text-blue-800 dark:text-blue-200'} p-6`}>
                <div className="flex items-start gap-4">
                  <Container size={24} className={isEmbedded ? 'text-indigo-500 shrink-0 mt-1' : 'text-blue-700 dark:text-blue-400 shrink-0 mt-1'} />
                  <div className="flex-1">
                    <h2 className={`text-lg font-semibold mb-2 ${isEmbedded ? 'text-slate-900' : 'text-blue-800 dark:text-blue-300'}`}>{t('dockerContainer')}</h2>
                    <p className={`text-sm mb-4 ${isEmbedded ? 'text-slate-700' : 'text-blue-800 dark:text-blue-200'}`}>
                      {t('operationsRequireHost')}
                    </p>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-3 mb-4">
                      {[
                        { title: t('containerManagement'), lines: [t('dockerQuickCommand'), t('dockerStopCommand'), t('dockerRestartCommand')] },
                        { title: t('monitoring'), lines: [t('dockerStatusCommand'), t('dockerLogsCommand'), t('dockerHelpCommand')] },
                        { title: t('buildSetup'), lines: [t('dockerComposeBuildCommand'), t('smartSetupCommand')] },
                        { title: t('hiddenOperations'), lines: [t('hiddenOperationsList.dependencyInstallation'), t('hiddenOperationsList.containerLifecycle'), t('hiddenOperationsList.volumeManagement')] }
                      ].map((block, index) => (
                        <div
                          key={block.title}
                          className={isEmbedded ? 'rounded-xl border border-slate-200 bg-white/70 p-3 text-slate-600' : 'bg-gray-50 dark:bg-gray-900/50 rounded p-3 border border-gray-200 dark:border-gray-700'}
                        >
                          <div className="text-xs font-semibold text-slate-500 mb-1">{block.title}</div>
                          {block.lines.map((line, lineIndex) => (
                            <div key={`${block.title}-${lineIndex}`} className="text-xs font-mono text-slate-700">
                              {index < 2 ? <code>{line}</code> : `• ${line}`}
                            </div>
                          ))}
                        </div>
                      ))}
                    </div>

                    <div className={isEmbedded ? 'flex items-start gap-2 text-xs text-slate-700 bg-white/70 rounded-xl p-3 border border-slate-200' : 'flex items-start gap-2 text-xs text-blue-800 dark:text-blue-300 bg-blue-50 dark:bg-blue-900/20 rounded p-3 border border-blue-200 dark:border-blue-800/30'}>
                      <span className="text-lg">💡</span>
                      <p>
                        <strong>{t('whyLabel')}</strong> {t('whyExplanation')}
                      </p>
                    </div>
                  </div>
                </div>
              </div>
            )}

            {/* System Control removed per request: Stop All / Exit button was removed from the UI */}

            {/* Native Operations - Hidden in Docker mode */}
            {environment?.environment_mode !== 'docker' && (
            <div className={`${cardBaseClass} p-6`}>
              <h2 className="text-lg font-semibold mb-4 flex items-center gap-2">
                <Package size={20} />
                {t('nativeOperations')}
              </h2>
              <div className="space-y-3">
                <button
                  onClick={() => runOperation('install-frontend-deps', t('operationSuccess'))}
                  disabled={loading}
                  className="w-full flex items-center justify-between px-4 py-3 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 disabled:bg-gray-200 dark:disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
                >
                  <span>{t('installFrontendDeps')}</span>
                  <Package size={18} />
                </button>
                <button
                  onClick={() => runOperation('install-backend-deps', t('operationSuccess'))}
                  disabled={loading}
                  className="w-full flex items-center justify-between px-4 py-3 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 disabled:bg-gray-200 dark:disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
                >
                  <span>{t('installBackendDeps')}</span>
                  <Package size={18} />
                </button>
                <div className="h-px bg-gray-200 dark:bg-gray-700 my-2" />
                <button
                  onClick={() => runOperation('cleanup', t('operationSuccess'))}
                  disabled={loading}
                  className="w-full flex items-center justify-between px-4 py-3 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 disabled:bg-gray-200 dark:disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
                >
                  <span>{t('cleanupDesc')}</span>
                  <Trash2 size={18} />
                </button>
                <button
                  onClick={() => runOperation('cleanup-obsolete', t('operationSuccess'))}
                  disabled={loading}
                  className="w-full flex items-center justify-between px-4 py-3 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 disabled:bg-gray-200 dark:disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
                >
                  <span>{t('cleanupObsoleteDesc') || 'Cleanup obsolete files (docs, unused)'} </span>
                  <Trash2 size={18} />
                </button>
                <div className="h-px bg-gray-200 dark:bg-gray-700 my-2" />
                <button
                  onClick={async () => {
                    const ok = confirm(t('confirmDockerCleanup') || 'Prune Docker (containers, images, build cache)?');
                    if (!ok) return;
                    const includeVolumes = confirm(t('confirmDockerCleanupVolumes') || 'Also prune unused volumes? WARNING: data volumes may be removed');
                    await runOperationPath(`/operations/docker-prune?include_volumes=${includeVolumes ? 'true' : 'false'}`, t('operationSuccess'));
                  }}
                  disabled={loading}
                  className="w-full flex items-center justify-between px-4 py-3 bg-orange-50 dark:bg-gray-700 hover:bg-orange-100 dark:hover:bg-gray-600 disabled:bg-gray-200 dark:disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
                >
                  <span>{t('dockerCleanupDesc') || 'Prune Docker (stopped containers, dangling images, build cache)'}</span>
                  <Trash2 size={18} />
                </button>
              </div>
            </div>
            )}

            {/* Docker operations - Hidden in Docker mode */}
            {environment?.environment_mode !== 'docker' && (
            <div className={`${cardBaseClass} p-6`}>
              <h2 className="text-lg font-semibold mb-4 flex items-center gap-2">
                <Container size={20} />
                {t('dockerOperations')}
              </h2>
              <div className="space-y-3">
                <button
                  onClick={() => runOperation('docker-build', t('operationSuccess'))}
                  disabled={loading || !status?.docker}
                  className="w-full flex items-center justify-between px-4 py-3 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 disabled:bg-gray-200 dark:disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
                >
                  <span>{t('dockerBuildDesc')}</span>
                  <Container size={18} />
                </button>
                <button
                  onClick={() => {
                    if (confirm(t('confirmDockerUpdateVolume') || 'Create a new versioned Docker data volume and update override. Migrate data from current volume if present?')) {
                      runOperationPath('/operations/docker-update-volume?migrate=true', t('operationSuccess'))
                    } else {
                      if (confirm(t('confirmDockerUpdateNoMigrate') || 'Proceed without data migration?')) {
                        runOperationPath('/operations/docker-update-volume?migrate=false', t('operationSuccess'))
                      }
                    }
                  }}
                  disabled={loading}
                  className="w-full flex items-center justify-between px-4 py-3 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 disabled:bg-gray-200 dark:disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
                >
                  <span>{t('dockerUpdateVolumeDesc') || 'Create and switch to a new versioned volume (writes docker-compose.override.yml)'}</span>
                  <Container size={18} />
                </button>
                {!status?.docker && (
                  <p className="text-sm text-yellow-700 dark:text-yellow-400">
                    {t('dockerStatus')}: {t('offline')}
                  </p>
                )}
              </div>
            </div>
            )}
          </div>
        )}

        {/* Updates Tab */}
        {activeTab === 'updates' && (
          <UpdatesPanel />
        )}

        {/* Diagnostics Tab */}
        {activeTab === 'diagnostics' && (
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <h2 className="text-lg font-semibold">{t('diagnosticsTitle')}</h2>
              <button
                onClick={fetchDiagnostics}
                disabled={loading}
                className="flex items-center gap-2 px-4 py-2 bg-indigo-600 hover:bg-indigo-700 disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
              >
                <RefreshCw size={16} />
                {t('refresh')}
              </button>
            </div>

            {diagnostics.map((diag, index) => (
              <div key={index} className={`${cardBaseClass} p-4`}>
                <div className="flex items-start gap-3">
                  {getDiagnosticIcon(diag.status)}
                  <div className="flex-1">
                    <div className="flex items-center justify-between">
                      <h3 className="font-medium">{diag.category}</h3>
                      <span className={`text-xs px-2 py-1 rounded-full ${
                        diag.status === 'ok' ? 'bg-green-50 dark:bg-green-900/30 text-green-700 dark:text-green-400' :
                        diag.status === 'warning' ? 'bg-yellow-50 dark:bg-yellow-900/30 text-yellow-700 dark:text-yellow-400' :
                        'bg-red-50 dark:bg-red-900/30 text-red-700 dark:text-red-400'
                      }`}>
                        {diag.status.toUpperCase()}
                      </span>
                    </div>
                    <p className="text-sm text-gray-600 dark:text-gray-400 mt-1">{diag.message}</p>
                      {/* Show SMS Schema Version if present in DB health check */}
                      {diag.category === 'Database' && diag.details && diag.details.sms_schema_version && (
                        <p className="text-sm mt-2"><span className="text-gray-600 dark:text-gray-400">{t('smsSchemaVersion') || 'SMS Schema Version'}:</span> <span className="ml-2 font-mono">{diag.details.sms_schema_version}</span></p>
                      )}
                    {diag.details && Object.keys(diag.details).length > 0 && (
                      <pre className="mt-2 text-xs bg-gray-50 dark:bg-gray-900 p-2 rounded border border-gray-200 dark:border-gray-700 overflow-x-auto">
                        {JSON.stringify(diag.details, null, 2)}
                      </pre>
                    )}
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}

        {/* Ports Tab */}
        {activeTab === 'ports' && (
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <h2 className="text-lg font-semibold">{t('portsTitle')}</h2>
              <button
                onClick={fetchPorts}
                disabled={tabLoading.ports}
                className="flex items-center gap-2 px-4 py-2 bg-indigo-600 hover:bg-indigo-700 disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
              >
                <RefreshCw size={16} />
                {t('refresh')}
              </button>
            </div>

            {tabUpdatedAt.ports && (
              <p className="text-xs text-gray-500">
                {t('lastUpdated') || 'Last updated'}: {formatTime(tabUpdatedAt.ports)}
              </p>
            )}

            {tabLoading.ports && ports.length === 0 ? (
              <div className={`${cardBaseClass} p-4 text-center text-gray-600 dark:text-gray-400`}>
                {t('loading') || 'Loading'}...
              </div>
            ) : ports.length === 0 ? (
              <div className={`${cardBaseClass} p-4 text-center text-gray-600 dark:text-gray-400`}>
                {t('noPortsAvailable') || 'No ports available'}
              </div>
            ) : (
              <div className={`${cardBaseClass} overflow-hidden`}>
                <table className="w-full">
                  <thead className="bg-gray-100 dark:bg-gray-700">
                    <tr>
                      <th className="px-4 py-3 text-left text-sm font-medium">{t('port')}</th>
                      <th className="px-4 py-3 text-left text-sm font-medium">{t('status')}</th>
                      <th className="px-4 py-3 text-left text-sm font-medium">{t('process')}</th>
                      <th className="px-4 py-3 text-left text-sm font-medium">{t('pid')}</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-gray-200 dark:divide-gray-700">
                    {ports.map((port) => (
                      <tr key={port.port} className="hover:bg-gray-100 dark:hover:bg-gray-700/50">
                        <td className="px-4 py-3 font-mono">{port.port}</td>
                        <td className="px-4 py-3">
                          <span className={`inline-flex items-center gap-1 px-2 py-1 text-xs rounded-full ${
                            port.in_use
                              ? 'bg-green-50 dark:bg-green-900/30 text-green-700 dark:text-green-400'
                              : 'bg-gray-100 dark:bg-gray-700 text-gray-600 dark:text-gray-400'
                          }`}>
                            {port.in_use ? t('inUse') : t('available')}
                          </span>
                        </td>
                        <td className="px-4 py-3 text-sm">{port.process_name || '-'}</td>
                        <td className="px-4 py-3 font-mono text-sm">{port.process_id || '-'}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        )}

        {/* Logs Tab */}
        {activeTab === 'logs' && (
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <h2 className="text-lg font-semibold">{t('logsTitle')}</h2>
              <button
                onClick={fetchLogs}
                disabled={tabLoading.logs}
                className="flex items-center gap-2 px-4 py-2 bg-indigo-600 hover:bg-indigo-700 disabled:bg-gray-600 disabled:cursor-not-allowed rounded-lg transition-colors"
              >
                <RefreshCw size={16} />
                {t('refresh')}
              </button>
            </div>

            {tabUpdatedAt.logs && (
              <p className="text-xs text-gray-500">
                {t('lastUpdated') || 'Last updated'}: {formatTime(tabUpdatedAt.logs)}
              </p>
            )}

            <div className={`${isEmbedded ? 'rounded-2xl border border-slate-200 bg-slate-50' : 'bg-gray-50 dark:bg-gray-900 border border-gray-200 dark:border-gray-700 rounded-lg'} p-4 font-mono text-xs overflow-x-auto max-h-[600px] overflow-y-auto`}>
              {tabLoading.logs && logs.length === 0 ? (
                <p className="text-gray-500">{t('loading') || 'Loading'}...</p>
              ) : logs.length === 0 ? (
                <p className="text-gray-500">{t('noLogsAvailable')}</p>
              ) : (
                logs.map((log, index) => {
                  try {
                    const logData = JSON.parse(log);
                    const levelColor =
                      logData.level === 'ERROR' ? 'text-red-700 dark:text-red-400' :
                      logData.level === 'WARNING' ? 'text-yellow-700 dark:text-yellow-400' :
                      logData.level === 'INFO' ? 'text-blue-700 dark:text-blue-400' :
                      'text-gray-600 dark:text-gray-400';

                    return (
                      <div key={index} className="py-1 border-b border-gray-200 dark:border-gray-800">
                        <span className="text-gray-500">{logData.timestamp}</span>
                        <span className={`ml-2 ${levelColor}`}>[{logData.level}]</span>
                        <span className="ml-2 text-gray-700 dark:text-gray-300">{logData.message}</span>
                      </div>
                    );
                  } catch {
                    return (
                      <div key={index} className="py-1 text-gray-600 dark:text-gray-400">
                        {log}
                      </div>
                    );
                  }
                })
              )}
            </div>
          </div>
        )}

        {/* Environment Tab */}
        {activeTab === 'environment' && (
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-semibold">{t('environmentTitle')}</h2>
              <button
                onClick={async () => {
                  const next = !showRuntimeDetails;
                  setShowRuntimeDetails(next);
                  if (next && !environment?.python_packages) {
                    // fetch extended details on demand
                    await fetchEnvironment(true);
                  }
                }}
                disabled={tabLoading.environment}
                className="flex items-center gap-2 px-3 py-2 text-sm bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 disabled:bg-gray-100/60 dark:disabled:bg-gray-600/60 rounded-md border border-gray-300 dark:border-gray-600"
              >
                {showRuntimeDetails ? t('hideRuntimeDetails') : t('showRuntimeDetails')}
              </button>
            </div>

            {tabUpdatedAt.environment && (
              <p className="text-xs text-gray-500">
                {t('lastUpdated') || 'Last updated'}: {formatTime(tabUpdatedAt.environment)}
              </p>
            )}

            {tabLoading.environment && !environment && (
              <div className={`${cardBaseClass} p-6 text-sm text-gray-500`}>
                {t('loading') || 'Loading'}...
              </div>
            )}

            {!tabLoading.environment && !environment && (
              <div className={`${cardBaseClass} p-6 text-sm text-gray-500`}>
                {t('noEnvironmentData') || 'No environment data available'}
              </div>
            )}
            {environment && (
            <div className={`${cardBaseClass} p-6`}>
              <div className="space-y-4">
                {environment.environment_mode === 'docker' && (
                  <div className="text-xs text-blue-800 dark:text-blue-300 bg-blue-50 dark:bg-blue-900/20 border border-blue-200 dark:border-blue-700/50 rounded-md px-3 py-2">
                    {t('dockerContainer')}
                  </div>
                )}
                {/* Application Info */}
                <div>
                  <h3 className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-2">{t('appInfo')}</h3>
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
                    {environment.app_version && (
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('appVersion')}:</span> <span className="ml-2 font-mono">{environment.app_version}</span></p>
                    )}
                    {environment.api_version && (
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('apiVersion')}:</span> <span className="ml-2 font-mono">{environment.api_version}</span></p>
                    )}
                    {environment.frontend_version && (
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('frontendVersion')}:</span> <span className="ml-2 font-mono">{environment.frontend_version}</span></p>
                    )}
                    {environment.git_revision && (
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('gitRevision')}:</span> <span className="ml-2 font-mono">{environment.git_revision}</span></p>
                    )}
                    {environment.environment_mode && (
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('runningIn')}:</span> <span className="ml-2 font-mono">{environment.environment_mode === 'docker' ? t('dockerContainer') : t('nativeMode')}</span></p>
                    )}
                      {environment.sms_schema_version && (
                        <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('smsSchemaVersion') || 'SMS Schema Version'}:</span> <span className="ml-2 font-mono">{environment.sms_schema_version}</span></p>
                      )}
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  <div>
                        <h3 className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-2">{t('python')}</h3>
                    <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('version')}:</span> <span className="ml-2 font-mono">{environment.python_version || t('notInstalled')}</span></p>
                    <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('path')}:</span> <span className="ml-2 font-mono text-xs break-all">{environment.python_path || '-'}</span></p>
                    <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('virtualEnv')}:</span> <span className="ml-2">{environment.venv_active ? t('yes') : t('no')}</span></p>
                  </div>

                  {environment.environment_mode !== 'docker' && (
                    <div>
                          <h3 className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-2">{t('nodejs')}</h3>
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('version')}:</span> <span className="ml-2 font-mono">{environment.node_version || t('notInstalled')}</span></p>
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('npm')}:</span> <span className="ml-2 font-mono">{environment.npm_version || t('notInstalled')}</span></p>
                      <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('path')}:</span> <span className="ml-2 font-mono text-xs break-all">{environment.node_path || '-'}</span></p>
                    </div>
                  )}

                  <div>
                        <h3 className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-2">{t('docker')}</h3>
                    <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('version')}:</span> <span className="ml-2 font-mono">{environment.docker_version || t('notInstalled')}</span></p>
                  </div>

                  <div>
                        <h3 className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-2">{t('system')}</h3>
                    <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('platform')}:</span> <span className="ml-2 font-mono">{environment.platform || '-'}</span></p>
                    <p className="text-sm"><span className="text-gray-600 dark:text-gray-400">{t('workingDir')}:</span> <span className="ml-2 font-mono text-xs break-all">{environment.cwd || '-'}</span></p>
                  </div>
                  {showRuntimeDetails && environment.python_packages && (
                    <div className="md:col-span-2">
                      <h3 className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-2">{t('runtimeDetails')}</h3>
                      <div className="bg-gray-50 dark:bg-gray-900 border border-gray-200 dark:border-gray-700 rounded p-3 overflow-x-auto">
                        <div className="text-xs text-gray-600 dark:text-gray-400 mb-2">{t('pythonPackages')}</div>
                        <table className="w-full text-sm">
                          <thead>
                            <tr className="text-gray-600 dark:text-gray-400">
                              <th className="text-left py-1 pr-4">{t('package')}</th>
                              <th className="text-left py-1">{t('version')}</th>
                            </tr>
                          </thead>
                          <tbody>
                            {environment.python_packages.map((pkg: unknown) => {
                              if (typeof pkg === 'string') {
                                // some health payloads return package entries as strings
                                return (
                                  <tr key={pkg}>
                                    <td className="py-1 pr-4 font-mono" colSpan={2}>{pkg}</td>
                                  </tr>
                                );
                              }
                              const { name, version } = pkg as { name?: string; version?: string };
                              return (
                                <tr key={name || JSON.stringify(pkg)}>
                                  <td className="py-1 pr-4 font-mono">{name}</td>
                                  <td className="py-1 font-mono">{version}</td>
                                </tr>
                              );
                            })}
                          </tbody>
                        </table>
                      </div>
                    </div>
                  )}
                </div>
              </div>
            </div>
          )}
          </div>
        )}

        {activeTab === 'maintenance' && (
          <div className="space-y-6">
            <div className="rounded-lg p-6 space-y-2">
              <p className="text-xs font-semibold uppercase tracking-[0.3em] text-indigo-500">
                {t('maintenance') || 'Maintenance'}
              </p>
              <h2 className="text-lg font-semibold flex items-center gap-2 text-slate-900">
                <Shield size={20} />
                {t('maintenanceTitle') || 'Maintenance Suite'}
              </h2>
              <p className="text-sm text-slate-600 max-w-3xl">{t('maintenanceSubtitle') || 'System administration, user management, backups, and database maintenance all in one place.'}</p>
            </div>

            {/* Admin Users Panel - Collapsible */}
            <div className="border rounded-lg overflow-hidden bg-white dark:bg-gray-800">
              <button
                type="button"
                onClick={() => setExpandAdminUsers(!expandAdminUsers)}
                className="w-full flex items-center justify-between px-6 py-4 border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
              >
                <h3 className="text-lg font-semibold text-gray-800 dark:text-gray-100">
                  {t('administratorUsersHeading') || 'User Management'}
                </h3>
                <ChevronDown
                  size={20}
                  className={`text-gray-500 dark:text-gray-400 transition-transform ${
                    expandAdminUsers ? 'rotate-180' : ''
                  }`}
                />
              </button>
              {expandAdminUsers && (
                <div className="p-6">
                  <AdminUsersPanel onToast={handleToast} />
                </div>
              )}
            </div>

            {/* RBACPanel: Only visible to admins - Collapsible */}
            {user?.role === 'admin' && (
              <div className="border rounded-lg overflow-hidden bg-white dark:bg-gray-800">
                <button
                  type="button"
                  onClick={() => setExpandRBAC(!expandRBAC)}
                  className="w-full flex items-center justify-between px-6 py-4 border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
                >
                  <h3 className="text-lg font-semibold text-gray-800 dark:text-gray-100">
                    {t('rbac.configuration') || 'RBAC Configuration'}
                  </h3>
                  <ChevronDown
                    size={20}
                    className={`text-gray-500 dark:text-gray-400 transition-transform ${
                      expandRBAC ? 'rotate-180' : ''
                    }`}
                  />
                </button>
                {expandRBAC && (
                  <div className="p-6">
                    <RBACPanel />
                  </div>
                )}
              </div>
            )}

            {/* Audit Log: who did what, and when. Only visible to admins - Collapsible */}
            {user?.role === 'admin' && (
              <div className="border rounded-lg overflow-hidden bg-white dark:bg-gray-800">
                <button
                  type="button"
                  onClick={() => setExpandAuditLog(!expandAuditLog)}
                  className="w-full flex items-center justify-between px-6 py-4 border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
                >
                  <h3 className="text-lg font-semibold text-gray-800 dark:text-gray-100">
                    {t('controlPanel.auditLog.title')}
                  </h3>
                  <ChevronDown
                    size={20}
                    className={`text-gray-500 dark:text-gray-400 transition-transform ${
                      expandAuditLog ? 'rotate-180' : ''
                    }`}
                  />
                </button>
                {expandAuditLog && (
                  <div className="p-6">
                    <AuditLogPanel />
                  </div>
                )}
              </div>
            )}

            {/* Email Configuration Panel: Only visible to admins - Collapsible */}
            {user?.role === 'admin' && (
              <div className="border rounded-lg overflow-hidden bg-white dark:bg-gray-800">
                <button
                  type="button"
                  onClick={() => setExpandEmailConfig(!expandEmailConfig)}
                  className="w-full flex items-center justify-between px-6 py-4 border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
                >
                  <h3 className="text-lg font-semibold text-gray-800 dark:text-gray-100">
                    {t('emailConfigurationHeading') || 'Email Configuration'}
                  </h3>
                  <ChevronDown
                    size={20}
                    className={`text-gray-500 dark:text-gray-400 transition-transform ${
                      expandEmailConfig ? 'rotate-180' : ''
                    }`}
                  />
                </button>
                {expandEmailConfig && (
                  <div className="p-6">
                    <EmailSettingsPanel />
                  </div>
                )}
              </div>
            )}

            {/* Import/Export Panel: Only visible to admins - Collapsible */}
            {user?.role === 'admin' && (
              <div className="border rounded-lg overflow-hidden bg-white dark:bg-gray-800">
                <button
                  type="button"
                  onClick={() => setExpandImportExport(!expandImportExport)}
                  className="w-full flex items-center justify-between px-6 py-4 border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
                >
                  <h3 className="text-lg font-semibold text-gray-800 dark:text-gray-100">
                    {t('importExportHeading') || 'Import/Export'}
                  </h3>
                  <ChevronDown
                    size={20}
                    className={`text-gray-500 dark:text-gray-400 transition-transform ${
                      expandImportExport ? 'rotate-180' : ''
                    }`}
                  />
                </button>
                {expandImportExport && (
                  <div className="p-6">
                    <ImportExportPage />
                  </div>
                )}
              </div>
            )}

            {/* System Operations and Database Management (backups, restore, clear): admins only.
                The server refuses most of it to a teacher, but with SMS Lite or a server run from
                source the Control API trusts the PC itself, so a teacher there could back up
                and restore (owner's decision, 2026-11-20, plan todos 58 and 63). */}
            {user?.role === 'admin' && (
            <>
            {/* DevTools Panel - Collapsible */}
            <div className="border rounded-lg overflow-hidden bg-white dark:bg-gray-800">
              <button
                type="button"
                onClick={() => setExpandDevTools(!expandDevTools)}
                className="w-full flex items-center justify-between px-6 py-4 border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
              >
                <h3 className="text-lg font-semibold text-gray-800 dark:text-gray-100">
                  {t('controlPanel.systemOperations') || 'System Operations'}
                </h3>
                <ChevronDown
                  size={20}
                  className={`text-gray-500 dark:text-gray-400 transition-transform ${
                    expandDevTools ? 'rotate-180' : ''
                  }`}
                />
              </button>
              {expandDevTools && (
                <div className="p-6 space-y-6">
                  <DevToolsPanel
                    variant="embedded"
                    showOperationsMonitorSummary={false}
                    showLegacyDatabaseTools
                    onToast={handleToast}
                  />
                  <div className="pt-6 border-t border-gray-200 dark:border-gray-700">
                    <h4 className="text-base font-semibold text-gray-800 dark:text-gray-100 mb-4">
                      {t('semesterArchiveHeading') || 'Semester Archive'}
                    </h4>
                    <SemesterArchivePage />
                  </div>
                </div>
              )}
            </div>

            {/* Database Management Section */}
            <div className="border rounded-lg overflow-hidden bg-white dark:bg-gray-800">
              <button
                type="button"
                onClick={() => setExpandDatabase(!expandDatabase)}
                className="w-full flex items-center justify-between px-6 py-4 border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
              >
                <h3 className="text-lg font-semibold text-gray-800 dark:text-gray-100">
                  {t('controlPanel.databaseManagement') || 'Database Management'}
                </h3>
                <ChevronDown
                  size={20}
                  className={`text-gray-500 dark:text-gray-400 transition-transform ${
                    expandDatabase ? 'rotate-180' : ''
                  }`}
                />
              </button>
              {expandDatabase && (
                <div className="p-6">
                  <DatabasePanel controlApi={CONTROL_API} />
                </div>
              )}
            </div>
            </>
            )}

          </div>
        )}

        {/* Rate Limits Tab */}
        {activeTab === 'rate-limits' && user?.role === 'admin' && (
          <div className="space-y-6">
            <div className="bg-linear-to-r/srgb from-yellow-50 to-orange-50 dark:from-yellow-900/20 dark:to-orange-900/20 border border-yellow-200 dark:border-yellow-700/50 rounded-lg p-6">
              <h2 className="text-lg font-semibold mb-2 flex items-center gap-2 text-yellow-800 dark:text-yellow-300">
                <Activity size={20} />
                {t('rateLimitsTitle') || 'Rate Limiting Configuration'}
              </h2>
              <p className="text-sm text-yellow-800 dark:text-yellow-200">{t('rateLimitsSubtitle')}</p>
            </div>

            <div className="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg p-6">
              <RateLimitAdjuster onToast={handleToast} />
            </div>
          </div>
        )}
      </main>
    </div>
  );
};

export default ControlPanel;
