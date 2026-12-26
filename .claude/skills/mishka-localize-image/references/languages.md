# Languages

`Languages` is `MishkaCmsCore.Runtime.Languages`, `Localized` is `MishkaCmsCore.Localized`, `Translations` is
`MishkaCmsCore.Runtime.Translations`.

## The language of a process

It is set in one place and read everywhere: on a request by the CMS's language plug (`Localize.Plug.PutLocale` inside it), in a
LiveView by `Languages.speak/1` at mount, which the core's hooks already call for the admin and the public page. Localize, every
Gettext backend and `t/1` then answer from the same tag, so a page passes no `locale:`. Read it back with `Languages.spoken/0`.

- **One text for another reader** (a mail to a buyer, a preview): `Languages.speaking(language, fn -> … end)`, or `locale:` on a
  single `Localized` call.
- **A task** starts with no language. On a page use `MishkaGervaz.Messages.start_async/4` and `assign_async/4`;
  LiveView's own functions of these names leave the language behind. Elsewhere wrap the function:
  `Task.async(MishkaGervaz.Messages.in_caller_locale(fun))`.
- **A job** has no caller. Its row or its arguments keep the reader's language, and the job words its text inside
  `Languages.speaking/2`. A `t/1` word in a job needs `Translations.put_site/1` too, as it is found by site and language.
- **A cache or a stored field** keeps the facts (a number, a date, a key), and the page words them: a cached sentence speaks the
  language of whoever came first.

## Language codes

A code is stored as `Languages.canonical/1` answers it, so `pt-br`, `pt_BR` and `pt-BR` are one language in every
filter and unique index; `Languages.segment/1` is its form in an address. A column for one holds 35 characters, as `zh-Hant-TW`
and longer are codes.

What a reader sees when their language has no text comes from the CLDR chain, not from cutting at the first dash: `pt-AO` reads
`pt-PT` before `pt`, and `zh-TW` must never read `zh`. `t/1` walks it. For your own rows ask
`MishkaCmsCore.Runtime.States.TranslationsState.chain/2` (site, language) and take the first language that has a text, then the
site's main one. The list holds the site's languages alone. When you compare tags yourself, compare what
`Localize.Locale.fallback_chain/2` answers with `resolved_locale_id`.

A language a site drops keeps its texts: they are hidden, and come back with it. Read `Languages.site/1` when you draw, never into a
module attribute. A process that keeps the list subscribes to `Languages.topic/0` and reads again on
`{:site_languages_changed, site_id}`. An admin LiveView does not get that message, as the core's `Nav` hook keeps it for the language
menu: prove with a test that yours follows. A main language can change too, so a text in it may be missing.

## Direction

`dir={Languages.direction(language)}` goes on the page or on the piece in another language, together with `lang`. `lang` names the
language the text is in, not the one it is about: the word "German" on an English page is `lang="en"`. CSS uses the logical sides
(`ms-`, `start-`, `text-start`).

## Numbers, money, lists, names, order

A figure in a template or a message is always formatted: `{@count}` and `"#{percent}%"` show Latin digits and a wrong place for the
sign to a Persian or an Arabic reader.

- Money is an integer in the smallest unit with its currency. The number of decimals is the currency's (0 for JPY, 3 for KWD) and
  comes from the library, as do the place of the sign and the digits. Give an amount somebody pays all of them:
  CLDR's default writes HUF, IDR, IRR and a dozen more with none, and 1,250.50 would read 1,250. That is
  `fractional_digits:` with the currency's `iso_digits`. Not `currency_digits: :iso`:
  in Localize 1.14.4 it rounds to a wrong step, and $19.99 reads $20.00.
- What a person types is read with `Localize.Number.Parser`, which knows their digits and separators.
- Sort names a person reads with `Localized.sort_by/3`. A list the database pages is sorted there; name its ICU collation, or say in
  the `@doc` that the order is the database's.
- An address or a mail with a domain in another script is stored as `MishkaCmsCore.Runtime.Idna` writes it (`email/1`,
  `host/1`) and shown with `display/1`, so its two spellings are one person.

## Messages

Gettext messages and the rows of `t/1` are both MessageFormat 2.

```elixir
gettext(".input {$count :number}\n.match $count\none {{{$count} product}}\n* {{{$count} products}}", count: count)
```

- `{$name}` is a placeholder; a literal brace is `\\{`. There is no `ngettext`.
- **Every message with a count and a noun is a `.match`, and gets the count as an integer.** Arabic has six forms and Russian
  four: a message that takes `Localized.number(count)`, a text, leaves a translator nothing to match on. The message formats
  the number itself.
- A count that names nothing (`{$count} on hold`) is handed over as an integer too: English needs no forms there, Arabic does.
- A sentence is one message. Pieces glued with `<>` or `Enum.join/2`, and a word lowered or capitalised afterwards, keep English
  order in every language.
- On a page a value comes wrapped in bidi isolates, which keep an Arabic name in an English sentence in place. They are characters, so
  text that leaves the page (mail, CSV, JSON, a stored note, a log, a page's title) is written with `Localized.plain/3` and a
  `gettext_noop/1` message. `Localized.unmark/1` cleans a sentence a page helper has already made.
- A number, an amount or a date in a CSV or JSON is the plain value (`1250.50`, `HUF`, `2026-12-23`), as a program reads it. Written
  for a Persian or an Arabic reader it carries their digits and marks of direction, which `unmark/1` leaves in.

## Two kinds of words

| | The catalogue: `gettext/2` | Runtime words: `t/1` |
|---|---|---|
| for | the admin, and what our code says | the public site: components, pages, layouts |
| translated in | the `.po` files of the site, filled by `mix mishka_cms_core.gettext.collect`, run in the site | the admin's Translations page, live at once |
| a language the site adds today | English until the site translates its catalogue and builds again | rows open for every key at once, text as soon as someone writes it |
| the key | the message itself | the English text, `%{name}` for a value; plural forms live in the row, English's too |

A site can add a language with no release, so what a visitor reads is `t/1` or a row of the site's own. Neither kind sees the other's
words: say on an admin page which of the two its words are.

**An extension brings its texts in English alone**, of both kinds: no `.po` file, no JSON of translations, no map of texts by language in
its code. The site that hosts it is where it is translated, so one site translates every extension in the same two places.

A key is a double-quoted literal inside `t/1` in a template. For keys looked up from code with
`Translations.translate/2` an extension does two things: register them (`Translations.register/2`), which gives the site an empty row in each of its languages
and leaves a row that is there alone, and name them on the event of `Translations.used_keys_event/0`, or "Remove unused" deletes them.
Register again when the site adds a language. The one value an extension writes is the English row of a key that counts, with its plural
forms, where that row is empty. mishka_blog does it so (`MishkaBlog.Provision.ensure_count_words!/1`).

## Addresses

Build every public address with `Languages.url/3`: how a language stands in it is the site's setting. The head's `hreflang` links
come from `MishkaCmsCore.Runtime.Seo.alternate_links/3`, one for each language the page truly has, and a switcher from
`Languages.switcher/2`, which names each language in itself. Put editions in `Languages.in_site_order/3` first. A link to another
language is an `href`, not a `navigate`: `<html lang dir>` is drawn once for a request. Reading the language out of a path belongs
to `Localize.Plug.LocalePrefix` in the core's plug.

## Test it

- `config :mishka_cms_core, :gettext_marks_untranslated, true` marks a word with no translation (`[ar] …`), so a page read in Arabic
  shows each literal that escaped.
- Speak in the test process: `Languages.speaking("ar", fn -> … end)`. A test that sets the language of the process is still
  `async: true`.
- For each: digits (`fa`, `ar-EG`), a count of 1, 2, 3, 11 and 100 in Arabic, money in JPY, EUR and KWD, a fallback, two
  processes in two languages at once, a task and a job, and no `\u2066` to `\u2069` in what leaves the page.
- Add a language to the site while the page is open, take it away, and make another one the main.
- Localize downloads the data of a language on first use where `allow_runtime_locale_download` is on; a release lists what it ships
  in `supported_locales`.
