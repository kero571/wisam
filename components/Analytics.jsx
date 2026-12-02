"use client";

import { useEffect, useState } from "react";
import Script from "next/script";

// Clarity wird NUR nach Einwilligung geladen.
const ID = process.env.NEXT_PUBLIC_CLARITY_ID;
const KEY = "cookie-consent"; // "granted" | "denied"
const OPEN = "open-cookie-settings";

function read() {
  try {
    return localStorage.getItem(KEY);
  } catch {
    return null;
  }
}
function save(v) {
  try {
    localStorage.setItem(KEY, v);
  } catch {}
}

export default function Analytics() {
  const [consent, setConsent] = useState(null);
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    const stored = read();
    setConsent(stored);
    if (!stored) setVisible(true);
    const open = () => setVisible(true);
    window.addEventListener(OPEN, open);
    return () => window.removeEventListener(OPEN, open);
  }, []);

  if (!ID) return null;

  const accept = () => {
    save("granted");
    setConsent("granted");
    setVisible(false);
  };

  const decline = () => {
    const wasGranted = consent === "granted";
    save("denied");
    setConsent("denied");
    setVisible(false);
    if (wasGranted) {
      try {
        window.clarity && window.clarity("consent", false);
      } catch {}
      window.location.reload();
    }
  };

  const btn =
    "flex-1 min-w-[110px] rounded-full border border-ink bg-white px-4 py-2.5 text-[13px] font-semibold text-ink transition hover:bg-ink hover:text-white";

  return (
    <>
      {consent === "granted" && (
        <Script id="ms-clarity" strategy="afterInteractive">
          {`(function(c,l,a,r,i,t,y){c[a]=c[a]||function(){(c[a].q=c[a].q||[]).push(arguments)};t=l.createElement(r);t.async=1;t.src="https://www.clarity.ms/tag/"+i;y=l.getElementsByTagName(r)[0];y.parentNode.insertBefore(t,y);})(window,document,"clarity","script",${JSON.stringify(
            ID
          )});window.clarity("consentv2",{ad_Storage:"denied",analytics_Storage:"granted"});`}
        </Script>
      )}

      {visible && (
        <div
          role="dialog"
          aria-label="Cookie-Einstellungen"
          className="fixed bottom-4 left-4 right-4 z-50 rounded-2xl border border-line bg-white p-4 text-[13px] leading-relaxed shadow-xl sm:right-auto sm:max-w-sm"
        >
          <p className="text-ink">
            Wir möchten mit Microsoft Clarity anonym auswerten, wie Besucher
            diese Website nutzen, um sie zu verbessern. Dabei werden Cookies
            gesetzt. Das passiert nur mit Ihrer Einwilligung, die Sie jederzeit
            widerrufen können. Mehr in der{" "}
            <a href="/datenschutz" className="underline">
              Datenschutzerklärung
            </a>
            .
          </p>
          {/* Beide Buttons bewusst gleich gestaltet (DSGVO) */}
          <div className="mt-3 flex flex-wrap gap-2">
            <button type="button" onClick={decline} className={btn}>
              Ablehnen
            </button>
            <button type="button" onClick={accept} className={btn}>
              Akzeptieren
            </button>
          </div>
        </div>
      )}
    </>
  );
}

/** Footer-Link: öffnet das Banner erneut (Widerruf / Änderung) */
export function CookieSettingsLink({ className = "" }) {
  if (!ID) return null;
  return (
    <button
      type="button"
      onClick={() => window.dispatchEvent(new Event(OPEN))}
      className={className}
    >
      COOKIE-EINSTELLUNGEN
    </button>
  );
}