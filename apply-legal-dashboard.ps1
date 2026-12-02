$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path

if (-not ((Test-Path "$root\package.json") -and (Test-Path "$root\data\defaults.js") -and (Test-Path "$root\components\admin\tabs.jsx"))) {
  Write-Host "X شغّل السكريبت من فولدر المشروع الرئيسي" -ForegroundColor Red
  exit 1
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
function Rd($rel) { [System.IO.File]::ReadAllText((Join-Path $root $rel), [System.Text.Encoding]::UTF8) }
function W($rel, $content) {
  $full = Join-Path $root $rel
  $dir = Split-Path $full -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  [System.IO.File]::WriteAllText($full, $content, $utf8)
  Write-Host "  OK  $rel" -ForegroundColor Green
}

# ---------- Backup ----------
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$bk = Join-Path $env:TEMP "wisam-backup-dashboard-$stamp"
foreach ($f in @('data\defaults.js','components\admin\tabs.jsx','app\impressum\page.js','app\datenschutz\page.js')) {
  $dst = Join-Path $bk $f
  New-Item -ItemType Directory -Path (Split-Path $dst -Parent) -Force | Out-Null
  Copy-Item (Join-Path $root $f) $dst
}
Write-Host "Backup -> $bk" -ForegroundColor Cyan

# ---------- 1) data/defaults.js : add legal ----------
$d = Rd 'data\defaults.js'
if ($d -notmatch 'legal:\s*\{') {
  $a1 = 'INQUIRY, FOOT,'
  $a2 = '  hero: HERO,'
  if ($d.Contains($a1) -and $d.Contains($a2)) {
    $d = $d.Replace($a1, 'INQUIRY, FOOT, LEGAL,')
    $d = $d.Replace($a2, "  legal: { ...LEGAL },`n  hero: HERO,")
    W 'data\defaults.js' $d
  } else {
    Write-Host "  !!  defaults.js شكله اتغيّر، ضيف legal: { ...LEGAL } و LEGAL في الـ import يدوياً" -ForegroundColor Yellow
  }
} else { Write-Host "  --  defaults.js فيه legal بالفعل" -ForegroundColor DarkGray }

# ---------- 2) components/admin/tabs.jsx : Legal tab ----------
$legalTab = @'
/* ===================== البيانات القانونية ===================== */
function LegalTab({ c, set }) {
  const { b } = makeBind(c, set);
  return (
    <div className="grid gap-4">
      <p className="rounded-2xl border border-line bg-white p-4 text-xs leading-6 text-mute">
        البيانات دي بتظهر في صفحتي <b className="text-ink">Impressum</b> و{" "}
        <b className="text-ink">Datenschutz</b>. القانون الألماني بيشترط إنها
        تكون صحيحة: الاسم الرسمي، العنوان، وإيميل شغّال فعلاً.
      </p>
      <Group title="المسؤول عن الموقع">
        <Field label="الاسم الرسمي الكامل" {...b("legal.name")} />
        <Field label="اسم النشاط التجاري" {...b("legal.business")} />
        <Field label="الشارع ورقم المبنى" {...b("legal.street")} />
        <Field label="الرمز البريدي والمدينة والدولة" {...b("legal.city")} />
      </Group>
      <Group title="التواصل">
        <Field label="التليفون" {...b("legal.phone")} />
        <Field label="الإيميل (لازم يكون شغّال)" {...b("legal.email")} />
      </Group>
      <Group title="الضرائب">
        <Field
          label="رقم ضريبة القيمة المضافة USt-IdNr. (سيبه فاضي لو مفيش)"
          {...b("legal.vat")}
        />
      </Group>
    </div>
  );
}

'@
$t = Rd 'components\admin\tabs.jsx'
if ($t -notmatch 'function LegalTab') {
  $anchorFn = '/* inputCls re-exported only to keep the import list honest */'
  $anchorTab = 'Comp: SiteTab },'
  if ($t.Contains($anchorFn) -and $t.Contains($anchorTab)) {
    $t = $t.Replace($anchorFn, $legalTab + $anchorFn)
    $t = $t.Replace($anchorTab, $anchorTab + "`n  { id: `"legal`", label: `"البيانات القانونية`", Comp: LegalTab },")
    W 'components\admin\tabs.jsx' $t
  } else {
    Write-Host "  !!  tabs.jsx شكله اتغيّر، ضيف LegalTab والتاب يدوياً" -ForegroundColor Yellow
  }
} else { Write-Host "  --  tabs.jsx فيه LegalTab بالفعل" -ForegroundColor DarkGray }

# ---------- 3) app/impressum/page.js ----------
$impressum = @'
import { getContent } from "@/lib/content";

export const metadata = { title: "Impressum" };

export default async function Page() {
  const c = await getContent();
  const L = c.legal || {};
  return (
    <main className="mx-auto max-w-2xl px-5 py-20">
      <a href="/" className="text-sm text-gold">
        ← Back
      </a>
      <h1 className="mt-6 font-serif text-4xl">Impressum</h1>

      <div className="mt-6 space-y-5 text-mute">
        <p>Angaben gemäß § 5 DDG</p>

        <p>
          {L.name}
          {L.business && (
            <>
              <br />
              Geschäftsbezeichnung: {L.business}
            </>
          )}
          <br />
          {L.street}
          <br />
          {L.city}
        </p>

        <p>
          <span className="font-semibold text-ink">Kontakt</span>
          <br />
          {L.phone && (
            <>
              Telefon: {L.phone}
              <br />
            </>
          )}
          E-Mail: {L.email}
        </p>

        {L.vat && (
          <p>
            <span className="font-semibold text-ink">
              Umsatzsteuer-Identifikationsnummer gemäß § 27a UStG
            </span>
            <br />
            {L.vat}
          </p>
        )}
      </div>
    </main>
  );
}
'@
W 'app\impressum\page.js' $impressum

# ---------- 4) app/datenschutz/page.js ----------
$datenschutz = @'
import { getContent } from "@/lib/content";

export const metadata = { title: "Datenschutzerklärung" };

function H({ children }) {
  return <h2 className="mt-8 font-serif text-2xl text-ink">{children}</h2>;
}

export default async function Page() {
  const c = await getContent();
  const L = c.legal || {};
  return (
    <main className="mx-auto max-w-2xl px-5 py-20">
      <a href="/" className="text-sm text-gold">
        ← Back
      </a>
      <h1 className="mt-6 font-serif text-4xl">Datenschutzerklärung</h1>

      <div className="mt-6 space-y-3 leading-relaxed text-mute">
        <H>1. Verantwortlicher</H>
        <p>
          {L.name}
          <br />
          {L.street}
          <br />
          {L.city}
          <br />
          {L.phone && (
            <>
              Telefon: {L.phone}
              <br />
            </>
          )}
          E-Mail: {L.email}
        </p>

        <H>2. Hosting (Vercel)</H>
        <p>
          Diese Website wird bei Vercel Inc., 440 N Barranca Ave #4133, Covina,
          CA 91723, USA gehostet. Beim Aufruf der Website werden technisch
          notwendige Daten (z. B. IP-Adresse, Datum und Uhrzeit, aufgerufene
          Seite, Browser, Betriebssystem) in Server-Logfiles verarbeitet.
          Rechtsgrundlage ist Art. 6 Abs. 1 lit. f DSGVO (sicherer und
          zuverlässiger Betrieb der Website). Eine Übermittlung in die USA ist
          möglich; sie stützt sich auf das EU-US Data Privacy Framework bzw.
          Standardvertragsklauseln.
        </p>

        <H>3. Bilder und Videos (Cloudinary)</H>
        <p>
          Bilder und Videos werden über Cloudinary ausgeliefert. Dabei wird
          Ihre IP-Adresse an Cloudinary übermittelt, damit die Inhalte geladen
          werden können (Art. 6 Abs. 1 lit. f DSGVO). Eine Übermittlung in
          Drittländer ist möglich.
        </p>

        <H>4. Inhalte und Anfragen (Google Firebase)</H>
        <p>
          Die Inhalte dieser Website werden in einer Datenbank von Google
          Firebase (Google Ireland Limited, Irland, bzw. Google LLC, USA)
          gespeichert und beim Aufbau der Seiten abgerufen. Wenn Sie das
          Anfrageformular absenden, werden Ihre Angaben (Name, E-Mail,
          Telefonnummer, Hochzeitsdatum, Ort, gewähltes Paket, Nachricht) in
          dieser Datenbank gespeichert. Eine Übermittlung in die USA ist
          möglich.
        </p>

        <H>5. Kontaktaufnahme (Anfrageformular, WhatsApp, E-Mail, Telefon)</H>
        <p>
          Wenn Sie uns über das Anfrageformular, WhatsApp, E-Mail oder Telefon
          kontaktieren, verarbeiten wir Ihre Angaben, um Ihre Anfrage zu
          beantworten. Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO
          (vorvertragliche Maßnahmen) bzw. Art. 6 Abs. 1 lit. f DSGVO. Die
          Daten werden gelöscht, sobald sie für den Zweck nicht mehr
          erforderlich sind und keine gesetzlichen Aufbewahrungspflichten
          bestehen. Bei Nutzung von WhatsApp gelten zusätzlich die
          Datenschutzbestimmungen von WhatsApp Ireland Limited.
        </p>

        <H>6. Webanalyse mit Microsoft Clarity</H>
        <p>
          Diese Website nutzt Microsoft Clarity, einen Dienst der Microsoft
          Ireland Operations Limited, One Microsoft Place, South County
          Business Park, Leopardstown, Dublin 18, Irland. Clarity erfasst, wie
          Besucher die Website nutzen (z. B. Mausbewegungen, Klicks,
          Scrolltiefe, Gerätetyp, ungefährer Standort), und erstellt daraus
          Heatmaps und Sitzungsaufzeichnungen. Eingaben in Formularfeldern
          werden dabei maskiert. Dafür werden Cookies gesetzt.
        </p>
        <p>
          Clarity wird nur geladen, wenn Sie über das Cookie-Banner eingewilligt
          haben (Art. 6 Abs. 1 lit. a DSGVO, § 25 Abs. 1 TDDDG). Sie können
          Ihre Einwilligung jederzeit über den Link „Cookie-Einstellungen“ im
          Fußbereich widerrufen.
        </p>
        <p>
          Eine Übermittlung von Daten in die USA ist möglich. Microsoft ist
          unter dem EU-US Data Privacy Framework zertifiziert. Weitere
          Informationen:{" "}
          <a
            className="underline"
            href="https://privacy.microsoft.com/de-de/privacystatement"
            target="_blank"
            rel="noopener noreferrer"
          >
            privacy.microsoft.com
          </a>
        </p>

        <H>7. Cookies und lokale Speicherung</H>
        <p>
          Ihre Entscheidung im Cookie-Banner wird im lokalen Speicher Ihres
          Browsers (localStorage) gespeichert. Das ist technisch erforderlich,
          um Ihre Auswahl zu berücksichtigen (§ 25 Abs. 2 Nr. 2 TDDDG). Alle
          weiteren Cookies, insbesondere die von Microsoft Clarity, werden nur
          nach Ihrer Einwilligung gesetzt.
        </p>

        <H>8. Externe Links</H>
        <p>
          Diese Website enthält Links zu externen Diensten wie Instagram und
          WhatsApp. Beim Anklicken verlassen Sie unsere Website; für die
          Datenverarbeitung dort ist der jeweilige Anbieter verantwortlich.
        </p>

        <H>9. Ihre Rechte</H>
        <p>
          Sie haben das Recht auf Auskunft (Art. 15 DSGVO), Berichtigung (Art.
          16), Löschung (Art. 17), Einschränkung der Verarbeitung (Art. 18),
          Datenübertragbarkeit (Art. 20) und Widerspruch (Art. 21). Eine
          erteilte Einwilligung können Sie jederzeit mit Wirkung für die
          Zukunft widerrufen. Wenden Sie sich dazu an {L.email}.
        </p>

        <H>10. Beschwerderecht</H>
        <p>
          Sie haben das Recht, sich bei einer Datenschutz-Aufsichtsbehörde zu
          beschweren. Zuständig ist z. B. der Landesbeauftragte für den
          Datenschutz und die Informationsfreiheit Baden-Württemberg,
          Lautenschlagerstraße 20, 70173 Stuttgart.
        </p>
      </div>
    </main>
  );
}
'@
W 'app\datenschutz\page.js' $datenschutz

Write-Host "`nخلصنا. أعد تشغيل: npm run dev   ثم افتح /admin وهتلاقي تاب 'البيانات القانونية'" -ForegroundColor Cyan
