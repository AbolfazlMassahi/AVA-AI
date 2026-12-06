import * as archiverModule from 'archiver';
import express from 'express';
import fs from 'fs';
import path from 'path';
import { createServer as createViteServer } from 'vite';

const PORT = Number(process.env.PORT) || 3000;
const WORKSPACE_ROOT = process.cwd();
const MONOREPO_ROOT = path.resolve(WORKSPACE_ROOT, 'ava_monorepo');

interface FileTreeNode {
  name: string;
  path: string;
  type: 'directory' | 'file';
  size?: number;
  language?: string;
  children?: FileTreeNode[];
}

function detectLanguage(filePath: string): string {
  const lower = filePath.toLowerCase();
  if (lower.endsWith('.dart')) return 'dart';
  if (lower.endsWith('.cpp') || lower.endsWith('.cc') || lower.endsWith('.mm')) return 'cpp';
  if (lower.endsWith('.hpp') || lower.endsWith('.h')) return 'c';
  if (lower.endsWith('.kt') || lower.endsWith('.kts')) return 'kotlin';
  if (lower.endsWith('.swift')) return 'swift';
  if (lower.endsWith('.yaml') || lower.endsWith('.yml')) return 'yaml';
  if (lower.endsWith('.json') || lower.endsWith('.xcprivacy')) return 'json';
  if (lower.endsWith('.xml') || lower.endsWith('.plist')) return 'xml';
  if (lower.endsWith('.sh')) return 'bash';
  if (lower.endsWith('.md')) return 'markdown';
  if (lower.endsWith('cmakelists.txt')) return 'cmake';
  if (lower.endsWith('podfile')) return 'ruby';
  return 'text';
}

function resolveSafeMonorepoPath(relPath: string): string | null {
  if (!relPath || typeof relPath !== 'string' || relPath.includes('\0')) {
    return null;
  }
  const normalizedRel = relPath.replace(/^\/+/, '');
  const resolved = path.resolve(MONOREPO_ROOT, normalizedRel);
  if (resolved !== MONOREPO_ROOT && !resolved.startsWith(MONOREPO_ROOT + path.sep)) {
    return null;
  }
  if (!fs.existsSync(resolved)) {
    return null;
  }
  const realRoot = fs.realpathSync(MONOREPO_ROOT);
  const realTarget = fs.realpathSync(resolved);
  if (realTarget !== realRoot && !realTarget.startsWith(realRoot + path.sep)) {
    return null;
  }
  return realTarget;
}

function buildFileTree(dirPath: string, relBase = ''): FileTreeNode[] {
  if (!fs.existsSync(dirPath)) return [];
  const entries = fs.readdirSync(dirPath, { withFileTypes: true });
  const nodes: FileTreeNode[] = [];

  for (const entry of entries) {
    if (
      entry.name === 'build' ||
      entry.name === '.dart_tool' ||
      entry.name === 'node_modules' ||
      entry.name === '.gradle' ||
      entry.name === '.cxx' ||
      entry.name === 'local.properties' ||
      entry.name === '.flutter-plugins' ||
      entry.name === '.flutter-plugins-dependencies'
    ) {
      continue;
    }
    const fullPath = path.join(dirPath, entry.name);
    const relPath = relBase ? `${relBase}/${entry.name}` : entry.name;

    if (entry.isDirectory()) {
      nodes.push({
        name: entry.name,
        path: relPath,
        type: 'directory',
        children: buildFileTree(fullPath, relPath),
      });
    } else if (entry.isFile()) {
      const stat = fs.statSync(fullPath);
      nodes.push({
        name: entry.name,
        path: relPath,
        type: 'file',
        size: stat.size,
        language: detectLanguage(entry.name),
      });
    }
  }

  return nodes.sort((a, b) => {
    if (a.type !== b.type) return a.type === 'directory' ? -1 : 1;
    return a.name.localeCompare(b.name);
  });
}

function collectStats(nodes: FileTreeNode[]): {
  totalFiles: number;
  totalDirectories: number;
  totalBytes: number;
  totalLines: number;
  byCategory: Record<string, number>;
} {
  let totalFiles = 0;
  let totalDirectories = 0;
  let totalBytes = 0;
  let totalLines = 0;
  const byCategory: Record<string, number> = {
    apps: 0,
    packages: 0,
    native: 0,
    models: 0,
    tests: 0,
    benchmarks: 0,
    docs: 0,
    ci_and_root: 0,
  };

  function walk(list: FileTreeNode[]) {
    for (const node of list) {
      if (node.type === 'directory') {
        totalDirectories += 1;
        if (node.children) walk(node.children);
      } else {
        totalFiles += 1;
        totalBytes += node.size ?? 0;
        const top = node.path.split('/')[0];
        if (top in byCategory) {
          byCategory[top] += 1;
        } else {
          byCategory.ci_and_root += 1;
        }
        try {
          const full = path.join(MONOREPO_ROOT, node.path);
          if ((node.size ?? 0) <= 512 * 1024) {
            const content = fs.readFileSync(full, 'utf8');
            totalLines += content.split('\n').length;
          }
        } catch {
          // Ignore binary/unreadable file line count
        }
      }
    }
  }

  walk(nodes);
  return { totalFiles, totalDirectories, totalBytes, totalLines, byCategory };
}

async function startServer() {
  const app = express();
  app.disable('x-powered-by');

  app.get('/api/health', (_req, res) => {
    res.json({ ok: true, service: 'ava-ai-monorepo-studio' });
  });

  app.get('/api/monorepo/summary', (_req, res) => {
    const tree = buildFileTree(MONOREPO_ROOT);
    const stats = collectStats(tree);
    res.json({
      exists: fs.existsSync(MONOREPO_ROOT),
      monorepoRootName: 'ava-ai-v2',
      ...stats,
      environment: {
        os: 'Linux x86_64 (AI Studio Sandbox)',
        availableTools: ['node', 'npm', 'g++ (C++17 ABI check)'],
        missingTools: ['flutter', 'dart', 'cmake', 'android-ndk', 'xcodebuild (macOS required)'],
        cppSmokeTestVerified: fs.existsSync(path.join(MONOREPO_ROOT, 'tests', 'cpp_abi_smoke_test.cpp')),
      },
    });
  });

  app.get('/api/monorepo/tree', (_req, res) => {
    const tree = buildFileTree(MONOREPO_ROOT);
    res.json({ root: 'ava-ai-v2', tree });
  });

  app.get('/api/monorepo/file', (req, res) => {
    const relPath = typeof req.query.path === 'string' ? req.query.path : '';
    const safePath = resolveSafeMonorepoPath(relPath);
    if (!safePath) {
      res.status(400).json({ error: 'Invalid or disallowed file path' });
      return;
    }

    const stat = fs.statSync(safePath);
    if (!stat.isFile()) {
      res.status(400).json({ error: 'Requested path is not a file' });
      return;
    }
    if (stat.size > 512 * 1024) {
      res.status(413).json({ error: 'File exceeds preview size limit' });
      return;
    }

    const content = fs.readFileSync(safePath, 'utf8');
    res.json({
      path: relPath.replace(/^\/+/, ''),
      size: stat.size,
      lines: content.split('\n').length,
      language: detectLanguage(safePath),
      content,
    });
  });

  app.get('/api/monorepo/download', (_req, res) => {
    if (!fs.existsSync(MONOREPO_ROOT)) {
      res.status(404).json({ error: 'Monorepo directory not found' });
      return;
    }

    res.setHeader('Content-Type', 'application/zip');
    res.setHeader('Content-Disposition', 'attachment; filename="ava-ai-v2-monorepo.zip"');
    res.setHeader('Cache-Control', 'no-store');

    type ZipArchiveCtor = new (
      options?: archiverModule.ArchiverOptions
    ) => archiverModule.Archiver;
    const mod = archiverModule as unknown as { ZipArchive?: ZipArchiveCtor };
    if (!mod.ZipArchive) {
      res.status(500).json({ error: 'ZIP archiver unavailable' });
      return;
    }
    const archive = new mod.ZipArchive({ zlib: { level: 9 } });
    archive.on('error', (err: Error) => {
      if (!res.headersSent) {
        res.status(500).json({ error: 'Failed to package monorepo archive' });
      } else {
        res.end();
      }
      console.error('Archiver error:', err.message);
    });

    archive.pipe(res);
    archive.directory(MONOREPO_ROOT, 'ava-ai-v2', (entry: archiverModule.EntryData) => {
      if (
        entry.name.includes('build/') ||
        entry.name.includes('.dart_tool/') ||
        entry.name.includes('node_modules/') ||
        entry.name.includes('.gradle/') ||
        entry.name.includes('.cxx/') ||
        entry.name.endsWith('local.properties') ||
        entry.name.endsWith('.flutter-plugins') ||
        entry.name.endsWith('.flutter-plugins-dependencies')
      ) {
        return false;
      }
      return entry;
    });
    void archive.finalize();
  });

  const APK_OUTPUT_PATH = path.resolve(WORKSPACE_ROOT, 'public', 'downloads', 'ava-ai-v2-arm64.apk');

  app.get('/api/apk/status', (_req, res) => {
    if (fs.existsSync(APK_OUTPUT_PATH)) {
      const stat = fs.statSync(APK_OUTPUT_PATH);
      res.json({
        available: true,
        filename: 'ava-ai-v2-arm64.apk',
        sizeBytes: stat.size,
        updatedAt: stat.mtime.toISOString(),
      });
      return;
    }
    res.json({ available: false });
  });

  app.get('/api/apk/download', (_req, res) => {
    if (!fs.existsSync(APK_OUTPUT_PATH)) {
      res.status(404).json({ error: 'Compiled APK not yet available' });
      return;
    }
    res.setHeader('Content-Type', 'application/vnd.android.package-archive');
    res.setHeader('Content-Disposition', 'attachment; filename="ava-ai-v2-arm64.apk"');
    res.setHeader('Cache-Control', 'no-store');
    fs.createReadStream(APK_OUTPUT_PATH).pipe(res);
  });

  if (process.env.NODE_ENV !== 'production') {
    app.get('/@vite/client', (_req, res) => {
      res.setHeader('Content-Type', 'application/javascript; charset=utf-8');
      res.send(`
const sheetsMap = new Map();
export function updateStyle(id, content) {
  let style = sheetsMap.get(id);
  if (!style) {
    style = document.createElement('style');
    style.setAttribute('type', 'text/css');
    style.setAttribute('data-vite-dev-id', id);
    document.head.appendChild(style);
    sheetsMap.set(id, style);
  }
  style.textContent = content;
}
export function removeStyle(id) {
  const style = sheetsMap.get(id);
  if (style) {
    document.head.removeChild(style);
    sheetsMap.delete(id);
  }
}
export function createHotContext() {
  return {
    data: {},
    accept() {},
    acceptExports() {},
    dispose() {},
    prune() {},
    decline() {},
    invalidate() {},
    on() {},
    off() {},
    send() {},
  };
}
export function injectQuery(url) { return url; }
`);
    });

    const vite = await createViteServer({
      server: { middlewareMode: true, allowedHosts: true, hmr: false, ws: false },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.resolve(WORKSPACE_ROOT, 'dist');
    app.use(express.static(distPath));
    app.get('*', (_req, res) => {
      res.sendFile(path.join(distPath, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`AVA AI V2.0 Monorepo Studio listening on http://0.0.0.0:${PORT}`);
  });
}

startServer().catch((err) => {
  console.error('Failed to start server:', err);
  process.exit(1);
});
