import { Check, ChevronDown, ChevronRight, Copy, FileCode2, Folder, Search } from 'lucide-react';
import { useEffect, useMemo, useState } from 'react';
import { AppLang, UI_COPY } from '../data/i18n';

export interface FileTreeNode {
  name: string;
  path: string;
  type: 'directory' | 'file';
  size?: number;
  language?: string;
  children?: FileTreeNode[];
}

interface FilePayload {
  path: string;
  size: number;
  lines: number;
  language: string;
  content: string;
}

interface SourceExplorerProps {
  lang: AppLang;
  initialPath?: string | null;
}

const CATEGORY_IDS = [
  'all',
  'apps/ava_mobile/lib',
  'packages',
  'native',
  'apps/ava_mobile/android',
  'apps/ava_mobile/ios',
  'models',
] as const;

function flattenFiles(nodes: FileTreeNode[]): FileTreeNode[] {
  const out: FileTreeNode[] = [];
  for (const n of nodes) {
    if (n.type === 'file') out.push(n);
    if (n.children) out.push(...flattenFiles(n.children));
  }
  return out;
}

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  return `${(bytes / 1024).toFixed(1)} KB`;
}

export function SourceExplorer({ lang, initialPath }: SourceExplorerProps) {
  const t = UI_COPY[lang].explorer;
  const [tree, setTree] = useState<FileTreeNode[]>([]);
  const [loadingTree, setLoadingTree] = useState(true);
  const [selectedPath, setSelectedPath] = useState<string>(
    initialPath || 'native/ava_inference_core/include/ava_inference_c_api.h'
  );
  const [fileData, setFileData] = useState<FilePayload | null>(null);
  const [loadingFile, setLoadingFile] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [category, setCategory] = useState<string>('all');
  const [expandedDirs, setExpandedDirs] = useState<Record<string, boolean>>({
    apps: true,
    'apps/ava_mobile': true,
    'apps/ava_mobile/lib': true,
    packages: true,
    native: true,
    'native/ava_inference_core': true,
    models: true,
    docs: true,
  });
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    if (initialPath) {
      setSelectedPath(initialPath);
    }
  }, [initialPath]);

  useEffect(() => {
    let active = true;
    setLoadingTree(true);
    fetch('/api/monorepo/tree')
      .then((res) => res.json())
      .then((data) => {
        if (!active) return;
        setTree(data.tree ?? []);
        setLoadingTree(false);
      })
      .catch(() => {
        if (!active) return;
        setError(t.loadTreeError);
        setLoadingTree(false);
      });
    return () => {
      active = false;
    };
  }, [t.loadTreeError]);

  useEffect(() => {
    if (!selectedPath) return;
    let active = true;
    setLoadingFile(true);
    setError(null);
    fetch(`/api/monorepo/file?path=${encodeURIComponent(selectedPath)}`)
      .then(async (res) => {
        if (!res.ok) throw new Error('Failed to load file');
        return res.json();
      })
      .then((data: FilePayload) => {
        if (!active) return;
        setFileData(data);
        setLoadingFile(false);
      })
      .catch(() => {
        if (!active) return;
        setError(`${t.loadFileError} ${selectedPath}`);
        setLoadingFile(false);
      });
    return () => {
      active = false;
    };
  }, [selectedPath, t.loadFileError]);

  const flatMatches = useMemo(() => {
    const all = flattenFiles(tree);
    return all.filter((f) => {
      const matchesCat =
        category === 'all'
          ? true
          : category === 'models'
            ? f.path.startsWith('models') || f.path.startsWith('.github') || f.path.startsWith('docs')
            : f.path.startsWith(category);
      const matchesSearch =
        !search.trim() || f.path.toLowerCase().includes(search.trim().toLowerCase());
      return matchesCat && matchesSearch;
    });
  }, [tree, category, search]);

  const useFlatList = Boolean(search.trim()) || category !== 'all';

  function toggleDir(dirPath: string) {
    setExpandedDirs((prev) => ({ ...prev, [dirPath]: !prev[dirPath] }));
  }

  function renderTreeNodes(nodes: FileTreeNode[], depth = 0) {
    return nodes.map((node) => {
      if (node.type === 'directory') {
        const isOpen = !!expandedDirs[node.path];
        return (
          <div key={node.path}>
            <button
              type="button"
              onClick={() => toggleDir(node.path)}
              style={{ paddingLeft: `${depth * 14 + 10}px` }}
              className="w-full flex items-center gap-1.5 py-1.5 pr-2 text-left text-xs font-medium text-[#334155] dark:text-[#CBD5E1] hover:bg-[#EEF2FB] dark:hover:bg-[#172040] rounded-md transition-colors"
            >
              {isOpen ? (
                <ChevronDown className="w-3.5 h-3.5 shrink-0 text-[#64748B]" />
              ) : (
                <ChevronRight className="w-3.5 h-3.5 shrink-0 text-[#64748B]" />
              )}
              <Folder className="w-3.5 h-3.5 shrink-0 text-[#7C3AED] dark:text-[#8B5CF6]" />
              <span className="truncate">{node.name}</span>
            </button>
            {isOpen && node.children && renderTreeNodes(node.children, depth + 1)}
          </div>
        );
      }

      const isSelected = selectedPath === node.path;
      return (
        <button
          key={node.path}
          type="button"
          onClick={() => setSelectedPath(node.path)}
          style={{ paddingLeft: `${depth * 14 + 24}px` }}
          className={`w-full flex items-center justify-between gap-2 py-1.5 pr-2 text-left text-xs rounded-md transition-colors ${
            isSelected
              ? 'bg-[#6D28D9]/12 dark:bg-[#7C3AED]/25 text-[#6D28D9] dark:text-[#E2E8F0] font-semibold'
              : 'text-[#475569] dark:text-[#94A3B8] hover:bg-[#EEF2FB] dark:hover:bg-[#172040]'
          }`}
        >
          <span className="flex items-center gap-1.5 min-w-0">
            <FileCode2 className="w-3.5 h-3.5 shrink-0 text-[#0891B2] dark:text-[#22D3EE]" />
            <span className="truncate">{node.name}</span>
          </span>
        </button>
      );
    });
  }

  async function handleCopy() {
    if (!fileData) return;
    await navigator.clipboard.writeText(fileData.content);
    setCopied(true);
    setTimeout(() => setCopied(false), 1800);
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-3">
        <div className="flex items-center gap-1 p-1 bg-[#EEF2FB] dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-lg overflow-x-auto">
          {CATEGORY_IDS.map((catId) => (
            <button
              key={catId}
              type="button"
              onClick={() => setCategory(catId)}
              className={`px-3 py-1.5 text-xs font-medium rounded-md whitespace-nowrap shrink-0 transition-colors ${
                category === catId
                  ? 'bg-white dark:bg-[#1E2A52] text-[#0F172A] dark:text-white shadow-sm'
                  : 'text-[#475569] dark:text-[#94A3B8] hover:text-[#0F172A] dark:hover:text-white'
              }`}
            >
              {t.categories[catId]}
            </button>
          ))}
        </div>

        <div className="relative w-full lg:w-72">
          <Search className="w-4 h-4 text-[#64748B] absolute start-3 top-1/2 -translate-y-1/2 pointer-events-none" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder={t.searchPlaceholder}
            className="w-full ps-9 pe-3 py-2 text-xs bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-lg text-[#0F172A] dark:text-[#F1F5F9] placeholder:text-[#64748B] focus:outline-none focus:border-[#0891B2] dark:focus:border-[#22D3EE]"
          />
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-4 min-h-[620px]">
        <aside
          dir="ltr"
          className="lg:col-span-4 xl:col-span-3 bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-3 overflow-y-auto max-h-[680px]"
        >
          <div className="flex items-center justify-between pb-2 mb-2 border-b border-[#DCE3F2] dark:border-[#253058] text-xs text-[#64748B] dark:text-[#94A3B8]">
            <span>ava-ai-v2/</span>
            <span className="font-mono-code">
              {flatMatches.length} {t.filesUnit}
            </span>
          </div>

          {loadingTree ? (
            <div className="space-y-2 py-2">
              {Array.from({ length: 8 }).map((_, i) => (
                <div key={i} className="h-6 rounded bg-[#EEF2FB] dark:bg-[#172040]" />
              ))}
            </div>
          ) : useFlatList ? (
            flatMatches.length === 0 ? (
              <p className="text-xs text-[#64748B] py-6 text-center">{t.noMatches}</p>
            ) : (
              <div className="space-y-0.5">
                {flatMatches.map((file) => {
                  const isSelected = selectedPath === file.path;
                  return (
                    <button
                      key={file.path}
                      type="button"
                      onClick={() => setSelectedPath(file.path)}
                      className={`w-full text-left px-2.5 py-2 rounded-md text-xs transition-colors ${
                        isSelected
                          ? 'bg-[#6D28D9]/12 dark:bg-[#7C3AED]/25 text-[#6D28D9] dark:text-white font-semibold'
                          : 'text-[#475569] dark:text-[#94A3B8] hover:bg-[#EEF2FB] dark:hover:bg-[#172040]'
                      }`}
                    >
                      <div className="truncate font-mono-code">{file.path}</div>
                    </button>
                  );
                })}
              </div>
            )
          ) : (
            <div className="space-y-0.5">{renderTreeNodes(tree)}</div>
          )}
        </aside>

        <section className="lg:col-span-8 xl:col-span-9 bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl flex flex-col overflow-hidden max-h-[680px]">
          <div className="flex flex-wrap items-center justify-between gap-3 px-4 py-3 border-b border-[#DCE3F2] dark:border-[#253058] bg-[#F8FAFD] dark:bg-[#0C1226]">
            <div className="min-w-0" dir="ltr">
              <div className="text-xs font-mono-code font-semibold text-[#0F172A] dark:text-[#F1F5F9] truncate">
                {selectedPath}
              </div>
              {fileData && (
                <div className="text-xs text-[#64748B] dark:text-[#94A3B8] mt-0.5 flex items-center gap-2 font-mono-code">
                  <span>{fileData.language}</span>
                  <span aria-hidden="true">·</span>
                  <span>
                    {fileData.lines} {t.linesUnit}
                  </span>
                  <span aria-hidden="true">·</span>
                  <span>{formatBytes(fileData.size)}</span>
                </div>
              )}
            </div>

            <button
              type="button"
              onClick={handleCopy}
              disabled={!fileData}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 text-xs font-medium rounded-lg border border-[#DCE3F2] dark:border-[#253058] bg-white dark:bg-[#172040] text-[#0F172A] dark:text-[#F1F5F9] hover:border-[#7C3AED] transition-colors whitespace-nowrap shrink-0 disabled:opacity-50"
            >
              {copied ? <Check className="w-3.5 h-3.5 text-[#16A34A]" /> : <Copy className="w-3.5 h-3.5" />}
              {copied ? t.copied : t.copySource}
            </button>
          </div>

          <div dir="ltr" className="flex-1 overflow-auto p-4 bg-[#FAFBFD] dark:bg-[#070B19]">
            {loadingFile ? (
              <div className="space-y-2">
                {Array.from({ length: 12 }).map((_, i) => (
                  <div key={i} className="h-4 rounded bg-[#EEF2FB] dark:bg-[#10172E]" />
                ))}
              </div>
            ) : error ? (
              <div className="text-sm text-[#DC2626]">{error}</div>
            ) : fileData ? (
              <pre className="text-xs leading-6 font-mono-code text-[#1E293B] dark:text-[#E2E8F0] whitespace-pre overflow-x-auto">
                {fileData.content.split('\n').map((line, index) => (
                  <div key={index} className="table-row">
                    <span className="table-cell select-none pr-4 text-right text-[#94A3B8] dark:text-[#475569] w-10">
                      {index + 1}
                    </span>
                    <span className="table-cell">{line || ' '}</span>
                  </div>
                ))}
              </pre>
            ) : null}
          </div>
        </section>
      </div>
    </div>
  );
}
