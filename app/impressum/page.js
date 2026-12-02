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