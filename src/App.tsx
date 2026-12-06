import {
  AlertTriangle,
  CheckCircle2,
  Download,
  FolderGit2,
  Languages,
  Moon,
  Smartphone,
  Sun,
} from 'lucide-react';
import { useEffect, useState } from 'react';
import { DesignAndScreensView } from './components/DesignAndScreensView';
import { HardwareAndBuildView } from './components/HardwareAndBuildView';
import { SourceExplorer } from './components/SourceExplorer';
import { AppLang, LANG_META, UI_COPY } from './data/i18n';

type NavTab = 'overview' | 'explorer' | 'design' | 'hardware';

interface MonorepoSummary {
  exists: boolean;
  monorepoRootName: string;
  totalFiles: number;
  totalDirectories: number;
  totalBytes: number;
  totalLines: number;
  byCategory: Record<string, number>;
  environment: {
    os: string;
    availableTools: string[];
    missingTools: string[];
    cppSmokeTestVerified: boolean;
  };
}

export default function App() {
  const [lang, setLang] = useState<AppLang>('fa');
  const [activeTab, setActiveTab] = useState<NavTab>('overview');
  const [isDark, setIsDark] = useState(true);
  const [summary, setSummary] = useState<MonorepoSummary | null>(null);
  const [apkStatus, setApkStatus] = useState<{ available: boolean; filename?: string; sizeBytes?: number } | null>(null);
  const [explorerFile, setExplorerFile] = useState<string | null>(null);
  const [imageFailed, setImageFailed] = useState(false);

  const t = UI_COPY[lang];
  const dir = LANG_META[lang].dir;

  useEffect(() => {
    const root = document.documentElement;
    root.lang = LANG_META[lang].htmlLang;
    root.dir = dir;
  }, [lang, dir]);

  useEffect(() => {
    const root = document.documentElement;
    if (isDark) {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
  }, [isDark]);

  useEffect(() => {
    fetch('/api/monorepo/summary')
      .then((res) => res.json())
      .then((data: MonorepoSummary) => setSummary(data))
      .catch(() => setSummary(null));

    fetch('/api/apk/status')
      .then((res) => res.json())
      .then((data) => setApkStatus(data))
      .catch(() => setApkStatus({ available: false }));
  }, []);

  function openInExplorer(filePath: string) {
    setExplorerFile(filePath);
    setActiveTab('explorer');
  }

  function handleDownloadZip() {
    const link = document.createElement('a');
    link.href = '/api/monorepo/download';
    link.download = 'ava-ai-v2-monorepo.zip';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  }

  function handleDownloadApk() {
    const link = document.createElement('a');
    link.href = '/api/apk/download';
    link.download = 'ava-ai-v2-arm64.apk';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  }

  const navItems: Array<[NavTab, string]> = [
    ['overview', t.nav.overview],
    ['explorer', t.nav.explorer],
    ['design', t.nav.design],
    ['hardware', t.nav.hardware],
  ];

  return (
    <div
      dir={dir}
      className="min-h-screen bg-[#F5F7FC] dark:bg-[#070B19] text-[#0F172A] dark:text-[#F1F5F9] transition-colors"
    >
      {/* Strict 3-Zone Top Bar Contract */}
      <header className="sticky top-0 z-30 border-b border-[#DCE3F2] dark:border-[#253058] bg-[#F5F7FC]/95 dark:bg-[#070B19]/95 backdrop-blur-sm">
        <div className="max-w-7xl mx-auto px-6 h-16 flex items-center justify-between gap-8">
          <a
            href="#overview"
            onClick={(e) => {
              e.preventDefault();
              setActiveTab('overview');
            }}
            className="text-lg font-bold tracking-tight text-[#0F172A] dark:text-white whitespace-nowrap shrink-0"
          >
            {t.brand}
          </a>

          <nav className="hidden md:flex items-center gap-6 text-sm font-medium">
            {navItems.map(([id, label]) => (
              <button
                key={id}
                type="button"
                onClick={() => setActiveTab(id)}
                className={`py-1 whitespace-nowrap shrink-0 transition-colors border-b-2 ${
                  activeTab === id
                    ? 'border-[#6D28D9] dark:border-[#22D3EE] text-[#0F172A] dark:text-white'
                    : 'border-transparent text-[#475569] dark:text-[#94A3B8] hover:text-[#0F172A] dark:hover:text-white'
                }`}
              >
                {label}
              </button>
            ))}
          </nav>

          <div className="flex items-center shrink-0">
            <button
              type="button"
              onClick={handleDownloadZip}
              className="inline-flex items-center gap-2 px-4 py-2 text-xs font-semibold rounded-lg bg-[#6D28D9] dark:bg-[#7C3AED] text-white hover:bg-[#5B21B6] dark:hover:bg-[#6D28D9] transition-colors whitespace-nowrap shrink-0"
            >
              <Download className="w-3.5 h-3.5" />
              {t.downloadZip}
            </button>
          </div>
        </div>
      </header>

      {/* Mobile Tab Strip */}
      <div className="md:hidden border-b border-[#DCE3F2] dark:border-[#253058] px-4 py-2 flex items-center gap-2 overflow-x-auto bg-white dark:bg-[#0C1226]">
        {navItems.map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setActiveTab(id)}
            className={`px-3 py-1.5 text-xs font-medium rounded-md whitespace-nowrap shrink-0 ${
              activeTab === id
                ? 'bg-[#6D28D9] text-white'
                : 'text-[#475569] dark:text-[#94A3B8]'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {/* Contextual Workspace Toolbar: Trilingual FA / EN / AR Switcher + Theme Toggle */}
      <div className="border-b border-[#DCE3F2] dark:border-[#253058] bg-white/60 dark:bg-[#0B1124]">
        <div className="max-w-7xl mx-auto px-6 py-2.5 flex flex-wrap items-center justify-between gap-3 text-xs text-[#475569] dark:text-[#94A3B8]">
          <div className="flex flex-wrap items-center gap-2">
            <span className="font-semibold text-[#0F172A] dark:text-[#E2E8F0]">
              {t.toolbarTitle}
            </span>
            <span aria-hidden="true">·</span>
            <span>{t.toolbarTagline}</span>
          </div>

          <div className="flex items-center gap-2.5 flex-wrap">
            <div
              role="group"
              aria-label="Language selector"
              className="inline-flex items-center gap-1 p-0.5 rounded-lg border border-[#DCE3F2] dark:border-[#253058] bg-[#EEF2FB] dark:bg-[#10172E]"
            >
              <Languages className="w-3.5 h-3.5 mx-1.5 text-[#64748B] dark:text-[#94A3B8] shrink-0" />
              {(['fa', 'en', 'ar'] as AppLang[]).map((code) => (
                <button
                  key={code}
                  type="button"
                  onClick={() => setLang(code)}
                  className={`px-2.5 py-1 text-xs font-medium rounded-md whitespace-nowrap shrink-0 transition-colors ${
                    lang === code
                      ? 'bg-white dark:bg-[#1E2A52] text-[#0F172A] dark:text-white shadow-sm'
                      : 'text-[#475569] dark:text-[#94A3B8] hover:text-[#0F172A] dark:hover:text-white'
                  }`}
                >
                  {LANG_META[code].label}
                </button>
              ))}
            </div>

            <button
              type="button"
              onClick={() => setIsDark((prev) => !prev)}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-[#DCE3F2] dark:border-[#253058] bg-white dark:bg-[#10172E] text-[#0F172A] dark:text-[#F1F5F9] hover:border-[#7C3AED] transition-colors whitespace-nowrap shrink-0"
            >
              {isDark ? <Sun className="w-3.5 h-3.5 text-[#22D3EE]" /> : <Moon className="w-3.5 h-3.5 text-[#6D28D9]" />}
              {isDark ? t.switchToLight : t.switchToDark}
            </button>
          </div>
        </div>
      </div>

      <main className="max-w-7xl mx-auto px-6 py-8">
        {activeTab === 'overview' && (
          <div className="space-y-10">
            <section className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-stretch">
              <div className="lg:col-span-6 flex flex-col justify-between gap-6">
                <div className="space-y-4">
                  <div className="text-xs font-medium text-[#6D28D9] dark:text-[#22D3EE]">
                    {t.hero.kicker}
                  </div>
                  <h1 className="text-3xl sm:text-4xl font-bold tracking-tight text-[#0F172A] dark:text-white leading-tight [text-wrap:balance]">
                    {t.hero.title}
                  </h1>
                  <p className="text-sm sm:text-base leading-7 text-[#475569] dark:text-[#94A3B8]">
                    {t.hero.description}
                  </p>
                </div>

                <div className="flex flex-wrap items-center gap-3">
                  {apkStatus?.available && (
                    <button
                      type="button"
                      onClick={handleDownloadApk}
                      className="inline-flex items-center gap-2 px-5 py-2.5 text-sm font-semibold rounded-lg bg-[#16A34A] text-white hover:bg-[#15803D] transition-colors whitespace-nowrap shrink-0"
                    >
                      <Smartphone className="w-4 h-4" />
                      {t.downloadApk}
                      {apkStatus.sizeBytes ? (
                        <span className="font-mono-code text-xs opacity-90">
                          ({(apkStatus.sizeBytes / (1024 * 1024)).toFixed(1)} MB)
                        </span>
                      ) : null}
                    </button>
                  )}
                  <button
                    type="button"
                    onClick={handleDownloadZip}
                    className="inline-flex items-center gap-2 px-5 py-2.5 text-sm font-semibold rounded-lg bg-[#6D28D9] dark:bg-[#7C3AED] text-white hover:bg-[#5B21B6] dark:hover:bg-[#6D28D9] transition-colors whitespace-nowrap shrink-0"
                  >
                    <Download className="w-4 h-4" />
                    {t.hero.primaryCta}
                  </button>
                  <button
                    type="button"
                    onClick={() => setActiveTab('explorer')}
                    className="inline-flex items-center gap-2 px-5 py-2.5 text-sm font-medium rounded-lg border border-[#DCE3F2] dark:border-[#253058] bg-white dark:bg-[#10172E] text-[#0F172A] dark:text-[#F1F5F9] hover:border-[#7C3AED] transition-colors whitespace-nowrap shrink-0"
                  >
                    <FolderGit2 className="w-4 h-4" />
                    {t.hero.secondaryCta}
                  </button>
                </div>
              </div>

              <div className="lg:col-span-6 bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl overflow-hidden flex flex-col">
                {imageFailed ? (
                  <div className="flex-1 min-h-[260px] flex flex-col items-center justify-center p-8 text-center bg-gradient-to-br from-[#10172E] to-[#1D1640] text-white">
                    <div className="text-lg font-bold">{t.hero.blueprintFallbackTitle}</div>
                    <p className="text-xs text-slate-300 mt-2">{t.hero.blueprintFallbackSubtitle}</p>
                  </div>
                ) : (
                  <img
                    src="/assets/aistudio/AVA_AI__Offline_Persian_Assistant_Blueprint_31b6edd9.png"
                    alt={t.hero.blueprintAlt}
                    referrerPolicy="no-referrer"
                    onError={() => setImageFailed(true)}
                    className="w-full h-full object-cover lg:min-h-[300px]"
                  />
                )}
              </div>
            </section>

            <section className="grid grid-cols-2 lg:grid-cols-4 gap-4">
              <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-4">
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8]">{t.stats.generatedFiles}</div>
                <div className="text-2xl font-bold font-mono-code text-[#0F172A] dark:text-white mt-1">
                  {summary ? summary.totalFiles : '—'}
                </div>
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8] mt-1 font-mono-code">
                  {summary ? `${summary.totalLines.toLocaleString()} ${t.stats.linesOfCode}` : t.stats.scanningDisk}
                </div>
              </div>

              <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-4">
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8]">{t.stats.sharedPackages}</div>
                <div className="text-2xl font-bold font-mono-code text-[#0F172A] dark:text-white mt-1">
                  14
                </div>
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8] mt-1">
                  {t.stats.sharedPackagesSub}
                </div>
              </div>

              <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-4">
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8]">{t.stats.mobileScreens}</div>
                <div className="text-2xl font-bold font-mono-code text-[#0F172A] dark:text-white mt-1">
                  10
                </div>
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8] mt-1">
                  {t.stats.mobileScreensSub}
                </div>
              </div>

              <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-4">
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8]">{t.stats.cppCheck}</div>
                <div className="text-2xl font-bold text-[#16A34A] mt-1">
                  {t.stats.cppPassed}
                </div>
                <div dir="ltr" className="text-xs text-[#64748B] dark:text-[#94A3B8] mt-1 font-mono-code text-start">
                  g++ -std=c++17 -Wall -Wextra -Werror
                </div>
              </div>
            </section>

            <section className="grid grid-cols-1 lg:grid-cols-2 gap-6">
              <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-6 space-y-3">
                <div className="flex items-center gap-2 text-sm font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
                  <CheckCircle2 className="w-4 h-4 text-[#16A34A] shrink-0" />
                  {t.env.verifiedTitle}
                </div>
                <ul className="space-y-2 text-sm leading-6 text-[#475569] dark:text-[#94A3B8]">
                  {t.env.verifiedItems.map((line) => (
                    <li key={line}>· {line}</li>
                  ))}
                </ul>
              </div>

              <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-6 space-y-3">
                <div className="flex items-center gap-2 text-sm font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
                  <AlertTriangle className="w-4 h-4 text-[#D97706] shrink-0" />
                  {t.env.boundaryTitle}
                </div>
                <ul className="space-y-2 text-sm leading-6 text-[#475569] dark:text-[#94A3B8]">
                  {t.env.boundaryItems.map((line) => (
                    <li key={line}>· {line}</li>
                  ))}
                </ul>
                <div className="pt-1">
                  <button
                    type="button"
                    onClick={() => openInExplorer('docs/ENVIRONMENT_LIMITATIONS.md')}
                    className="text-xs font-medium text-[#6D28D9] dark:text-[#22D3EE] hover:underline"
                  >
                    {t.env.readLimitationsDoc}
                  </button>
                </div>
              </div>
            </section>
          </div>
        )}

        {activeTab === 'explorer' && <SourceExplorer lang={lang} initialPath={explorerFile} />}
        {activeTab === 'design' && <DesignAndScreensView lang={lang} onOpenFile={openInExplorer} />}
        {activeTab === 'hardware' && <HardwareAndBuildView lang={lang} />}
      </main>

      <footer className="border-t border-[#DCE3F2] dark:border-[#253058] mt-12">
        <div className="max-w-7xl mx-auto px-6 py-5 flex flex-wrap items-center justify-between gap-4 text-xs text-[#64748B] dark:text-[#94A3B8]">
          <span>{t.footer.copyright}</span>
          <div className="flex items-center gap-4">
            <button
              type="button"
              onClick={() => openInExplorer('docs/BUILD_AND_INSTALL.md')}
              className="hover:text-[#0F172A] dark:hover:text-white transition-colors"
            >
              {t.footer.buildGuide}
            </button>
            <button
              type="button"
              onClick={() => openInExplorer('docs/VOICE_CLONING_PIPELINE_EVALUATION.md')}
              className="hover:text-[#0F172A] dark:hover:text-white transition-colors"
            >
              {t.footer.voiceAudit}
            </button>
            <button
              type="button"
              onClick={handleDownloadZip}
              className="hover:text-[#0F172A] dark:hover:text-white transition-colors font-medium text-[#6D28D9] dark:text-[#22D3EE]"
            >
              {t.footer.downloadMonorepo}
            </button>
          </div>
        </div>
      </footer>
    </div>
  );
}
