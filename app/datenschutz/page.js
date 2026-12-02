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