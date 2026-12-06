import { Check, Copy, RotateCcw } from 'lucide-react';
import { useState } from 'react';
import { ACCEPTANCE_CHECKLIST, BUILD_COMMANDS } from '../data/avaSpecData';
import { AppLang, UI_COPY } from '../data/i18n';

interface HardwareAndBuildViewProps {
  lang: AppLang;
}

export function HardwareAndBuildView({ lang }: HardwareAndBuildViewProps) {
  const t = UI_COPY[lang].hardware;
  const [copiedIndex, setCopiedIndex] = useState<number | null>(null);
  const [checkedA52s, setCheckedA52s] = useState<Record<number, boolean>>({});
  const [checkedIphone, setCheckedIphone] = useState<Record<number, boolean>>({});

  async function copyCommand(idx: number, cmd: string) {
    await navigator.clipboard.writeText(cmd);
    setCopiedIndex(idx);
    setTimeout(() => setCopiedIndex(null), 1800);
  }

  const a52sDone = Object.values(checkedA52s).filter(Boolean).length;
  const iphoneDone = Object.values(checkedIphone).filter(Boolean).length;

  return (
    <div className="space-y-10">
      <section className="space-y-4">
        <div>
          <h2 className="text-xl font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
            {t.profilesTitle}
          </h2>
          <p className="text-sm text-[#475569] dark:text-[#94A3B8] mt-1 max-w-3xl">
            {t.profilesSubtitle}
          </p>
        </div>

        <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl overflow-x-auto">
          <table className="w-full text-start border-collapse text-sm">
            <thead>
              <tr className="border-b border-[#DCE3F2] dark:border-[#253058] text-xs text-[#64748B] dark:text-[#94A3B8]">
                <th className="py-3 px-4 font-medium text-start">{t.colSpec}</th>
                <th className="py-3 px-4 font-medium text-start">{t.colA52s}</th>
                <th className="py-3 px-4 font-medium text-start">{t.colIphone}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#DCE3F2] dark:divide-[#253058] text-xs sm:text-sm">
              {t.rows.map((row) => (
                <tr key={row.spec}>
                  <td className="py-3 px-4 font-medium text-[#0F172A] dark:text-[#F1F5F9]">
                    {row.spec}
                  </td>
                  <td className="py-3 px-4 text-[#334155] dark:text-[#CBD5E1]">
                    {row.a52s}
                  </td>
                  <td className="py-3 px-4 text-[#334155] dark:text-[#CBD5E1]">
                    {row.iphone}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <section className="space-y-4">
        <div>
          <h2 className="text-xl font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
            {t.buildTitle}
          </h2>
          <p className="text-sm text-[#475569] dark:text-[#94A3B8] mt-1">
            {t.buildSubtitle}
          </p>
        </div>

        <div className="space-y-3">
          {BUILD_COMMANDS.map((item, idx) => (
            <div
              key={item.command}
              className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl p-4 space-y-2"
            >
              <div className="flex items-center justify-between gap-3">
                <span className="text-xs font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
                  {item.label[lang]}
                </span>
                <button
                  type="button"
                  onClick={() => copyCommand(idx, item.command)}
                  className="inline-flex items-center gap-1.5 px-2.5 py-1 text-xs font-medium rounded-md border border-[#DCE3F2] dark:border-[#253058] text-[#334155] dark:text-[#CBD5E1] hover:border-[#7C3AED] transition-colors whitespace-nowrap shrink-0"
                >
                  {copiedIndex === idx ? (
                    <Check className="w-3.5 h-3.5 text-[#16A34A]" />
                  ) : (
                    <Copy className="w-3.5 h-3.5" />
                  )}
                  {copiedIndex === idx ? t.copied : t.copy}
                </button>
              </div>
              <pre
                dir="ltr"
                className="text-xs font-mono-code bg-[#F5F7FC] dark:bg-[#070B19] text-[#1E293B] dark:text-[#22D3EE] p-3 rounded-lg overflow-x-auto text-left"
              >
                {item.command}
              </pre>
            </div>
          ))}
        </div>
      </section>

      <section className="space-y-4">
        <div className="flex flex-wrap items-end justify-between gap-3">
          <div>
            <h2 className="text-xl font-semibold text-[#0F172A] dark:text-[#F1F5F9]">
              {t.acceptanceTitle}
            </h2>
            <p className="text-sm text-[#475569] dark:text-[#94A3B8] mt-1">
              {t.acceptanceSubtitle}
            </p>
          </div>
          <div className="flex items-center gap-4 text-xs font-mono-code text-[#475569] dark:text-[#94A3B8]">
            <span>Galaxy A52s: {a52sDone}/14</span>
            <span aria-hidden="true">·</span>
            <span>iPhone 14 Pro Max: {iphoneDone}/14</span>
            <button
              type="button"
              onClick={() => {
                setCheckedA52s({});
                setCheckedIphone({});
              }}
              className="inline-flex items-center gap-1 text-[#6D28D9] dark:text-[#22D3EE] hover:underline font-sans"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              {t.reset}
            </button>
          </div>
        </div>

        <div className="bg-white dark:bg-[#10172E] border border-[#DCE3F2] dark:border-[#253058] rounded-xl overflow-x-auto">
          <table className="w-full text-start border-collapse text-sm">
            <thead>
              <tr className="border-b border-[#DCE3F2] dark:border-[#253058] text-xs text-[#64748B] dark:text-[#94A3B8]">
                <th className="py-3 px-4 font-medium w-12 text-start">#</th>
                <th className="py-3 px-4 font-medium text-start">{t.colRequirement}</th>
                <th className="py-3 px-4 font-medium text-center w-36">Galaxy A52s</th>
                <th className="py-3 px-4 font-medium text-center w-40">iPhone 14 Pro Max</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#DCE3F2] dark:divide-[#253058]">
              {ACCEPTANCE_CHECKLIST.map((step) => (
                <tr key={step.id} className="hover:bg-[#F8FAFD] dark:hover:bg-[#151E3B]">
                  <td className="py-3 px-4 font-mono-code text-xs text-[#64748B]">
                    {String(step.id).padStart(2, '0')}
                  </td>
                  <td className="py-3 px-4">
                    <div className="font-medium text-[#0F172A] dark:text-[#F1F5F9]">
                      {step.title[lang]}
                    </div>
                    <div className="text-xs text-[#64748B] dark:text-[#94A3B8] mt-0.5">
                      {step.detail[lang]}
                    </div>
                  </td>
                  <td className="py-3 px-4 text-center">
                    <input
                      type="checkbox"
                      aria-label={`Galaxy A52s step ${step.id}`}
                      checked={!!checkedA52s[step.id]}
                      onChange={() =>
                        setCheckedA52s((prev) => ({ ...prev, [step.id]: !prev[step.id] }))
                      }
                      className="w-4 h-4 accent-[#7C3AED] cursor-pointer"
                    />
                  </td>
                  <td className="py-3 px-4 text-center">
                    <input
                      type="checkbox"
                      aria-label={`iPhone 14 Pro Max step ${step.id}`}
                      checked={!!checkedIphone[step.id]}
                      onChange={() =>
                        setCheckedIphone((prev) => ({ ...prev, [step.id]: !prev[step.id] }))
                      }
                      className="w-4 h-4 accent-[#0891B2] cursor-pointer"
                    />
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
