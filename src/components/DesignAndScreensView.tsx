import { ExternalLink } from 'lucide-react';
import { useState } from 'react';
import {
  AVA_SCREEN_SPECS,
  BLUEPRINT_CORRECTIONS,
  DESIGN_TOKENS,
} from '../data/avaSpecData';
import { AppLang, UI_COPY } from '../data/i18n';

interface DesignAndScreensViewProps {
  lang: AppLang;
  onOpenFile: (path: string) => void;
}

export function DesignAndScreensView({ lang, onOpenFile }: DesignAndScreensViewProps) {
  const t = UI_COPY[lang].design;
  const [activeScreenId, setActiveScreenId] = useState(AVA_SCREEN_SPECS[0].id);
  const activeScreen =
    AVA_SCREEN_SPECS.find((s) => s.id === activeScreenId) ?? AVA_SCREEN_SPECS[0];

  return (
    <div className="space-y-10">
      <section className="space-y-4">
        <div>
          <h2 className="text-xl font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
            {t.tokensTitle}
          </h2>
          <p className="text-sm text-[#475569] dark:text-[#94A3B8] mt-1 max-w-3xl">
            {t.tokensSubtitle}
          </p>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {DESIGN_TOKENS.map((item) => (
            <div
              key={item.token}
              className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-4 flex flex-col gap-3"
            >
              <div
                className="h-12 w-full rounded-lg border border-black/10 dark:border-white/10"
                style={{ backgroundColor: item.hex }}
              />
              <div>
                <div className="flex items-center justify-between gap-2">
                  <span className="text-sm font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
                    {item.name[lang]}
                  </span>
                  <span dir="ltr" className="text-xs font-mono-code text-[#475569] dark:text-[#94A3B8]">
                    {item.hex}
                  </span>
                </div>
                <div dir="ltr" className="text-xs font-mono-code text-[#6D28D9] dark:text-[#22D3EE] mt-0.5 text-start">
                  {item.token}
                </div>
                <p className="text-xs text-[#475569] dark:text-[#94A3B8] mt-1.5">
                  {item.role[lang]}
                </p>
              </div>
            </div>
          ))}
        </div>
      </section>

      <section className="space-y-4">
        <div className="flex flex-wrap items-end justify-between gap-3">
          <div>
            <h2 className="text-xl font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
              {t.screensTitle}
            </h2>
            <p className="text-sm text-[#475569] dark:text-[#94A3B8] mt-1">
              {t.screensSubtitle}
            </p>
          </div>
          <button
            type="button"
            onClick={() => onOpenFile(activeScreen.filePath)}
            className="inline-flex items-center gap-1.5 text-xs font-medium text-[#6D28D9] dark:text-[#22D3EE] hover:underline whitespace-nowrap shrink-0"
          >
            {t.inspectDart}
            <ExternalLink className="w-3.5 h-3.5" />
          </button>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-12 gap-4">
          <div className="lg:col-span-5 bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl divide-y divide-[#DCE3F2] dark:divide-[#253058]">
            {AVA_SCREEN_SPECS.map((screen, index) => {
              const selected = screen.id === activeScreen.id;
              return (
                <button
                  key={screen.id}
                  type="button"
                  onClick={() => setActiveScreenId(screen.id)}
                  className={`w-full text-start px-4 py-3 flex items-center justify-between gap-3 transition-colors ${
                    selected
                      ? 'bg-[#6D28D9]/10 dark:bg-[#7C3AED]/20'
                      : 'hover:bg-[#F5F7FC] dark:hover:bg-[#172040]'
                  }`}
                >
                  <div className="min-w-0">
                    <div className="text-xs text-[#64748B] dark:text-[#94A3B8] font-mono-code">
                      {String(index + 1).padStart(2, '0')}. {screen.title.en}
                    </div>
                    <div className="text-sm font-semibold text-[#0F172A] dark:text-[#F1F5F9] mt-0.5">
                      {screen.title[lang]}
                    </div>
                  </div>
                </button>
              );
            })}
          </div>

          <div className="lg:col-span-7 bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-6 flex flex-col justify-between gap-6">
            <div className="space-y-4">
              <div className="flex flex-wrap items-baseline justify-between gap-2 pb-4 border-b border-[#DCE3F2] dark:border-[#253058]">
                <h3 className="text-lg font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
                  {activeScreen.title[lang]}
                </h3>
                <span
                  dir="rtl"
                  className="text-sm font-semibold font-persian text-[#6D28D9] dark:text-[#22D3EE]"
                >
                  {activeScreen.persianTitle}
                </span>
              </div>

              <p className="text-sm leading-7 text-[#334155] dark:text-[#CBD5E1]">
                {activeScreen.summary[lang]}
              </p>

              <div className="space-y-2 pt-2">
                <div className="text-xs font-semibold text-[#64748B] dark:text-[#94A3B8]">
                  {t.implementedCapabilities}
                </div>
                <ul className="space-y-2">
                  {activeScreen.capabilities[lang].map((cap) => (
                    <li
                      key={cap}
                      className="text-sm text-[#0F172A] dark:text-[#E2E8F0] flex items-start gap-2"
                    >
                      <span className="text-[#6D28D9] dark:text-[#22D3EE] mt-0.5">·</span>
                      <span>{cap}</span>
                    </li>
                  ))}
                </ul>
              </div>
            </div>

            <div className="pt-4 border-t border-[#DCE3F2] dark:border-[#253058] flex flex-wrap items-center justify-between gap-3">
              <span dir="ltr" className="text-xs font-mono-code text-[#64748B] dark:text-[#94A3B8] truncate">
                {activeScreen.filePath}
              </span>
              <button
                type="button"
                onClick={() => onOpenFile(activeScreen.filePath)}
                className="px-4 py-2 text-xs font-medium rounded-lg bg-[#6D28D9] dark:bg-[#7C3AED] text-white hover:bg-[#5B21B6] dark:hover:bg-[#6D28D9] transition-colors whitespace-nowrap shrink-0"
              >
                {t.openInExplorer}
              </button>
            </div>
          </div>
        </div>
      </section>

      <section className="space-y-4">
        <div>
          <h2 className="text-xl font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
            {t.correctionsTitle}
          </h2>
          <p className="text-sm text-[#475569] dark:text-[#94A3B8] mt-1">
            {t.correctionsSubtitle}
          </p>
        </div>

        <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl overflow-x-auto">
          <table className="w-full text-start border-collapse text-sm">
            <thead>
              <tr className="border-b border-[#DCE3F2] dark:border-[#253058] text-xs text-[#64748B] dark:text-[#94A3B8]">
                <th className="py-3 px-4 font-medium text-start">{t.colScreen}</th>
                <th className="py-3 px-4 font-medium text-start">{t.colIssue}</th>
                <th className="py-3 px-4 font-medium text-end">{t.colCorrected}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#DCE3F2] dark:divide-[#253058]">
              {BLUEPRINT_CORRECTIONS.map((row) => (
                <tr key={row.correctedPersian}>
                  <td className="py-3 px-4 font-medium text-[#0F172A] dark:text-[#F1F5F9]">
                    {row.screen[lang]}
                  </td>
                  <td className="py-3 px-4 text-[#475569] dark:text-[#94A3B8]">
                    {row.blueprintIssue[lang]}
                  </td>
                  <td
                    dir="rtl"
                    className="py-3 px-4 font-persian font-semibold text-end text-[#6D28D9] dark:text-[#22D3EE]"
                  >
                    {row.correctedPersian}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
