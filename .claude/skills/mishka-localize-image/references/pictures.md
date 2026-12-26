# Pictures

`Derivatives`, `Picture` and `Inspect` are in `MishkaCmsCore.Runtime.Media`.

## Show one

A page never shows the original: it may be 8,000 pixels wide and weigh ten megabytes for a thumbnail.

```heex
<Picture.picture media={@photo} alt={@photo_alt} sizes="(min-width: 960px) 50vw, 100vw" />
```

- `media` is a Media row, or a map with `relative_path`, `dimensions` and `placeholder`. Load all three: without `dimensions` there is
  no `srcset`, and the page jumps when the picture arrives.
- `sizes` says how wide it is drawn. Left out it is `100vw`, and a card in four columns loads the largest file.
- The first picture a visitor sees takes `loading="eager"` and `fetchpriority="high"`; every other one stays lazy.
- The placeholder needs `id` and `nonce={@csp_nonce}`, as it is a `<style>` with the page's nonce.
- `alt` is what the seller or the writer wrote in the page's language, the name of the thing when they wrote nothing, and `""` when
  the same name stands beside it.
- One small fixed size, such as a swatch or a table's thumbnail, is `Derivatives.url(path, :tiny)` (96) or `:thumb` (320). The
  crop of both is square. `small` 480, `medium` 960 and `large` 1920 keep the shape.
- The picture of a shared link: give `MishkaCmsCore.Runtime.Seo` the row's address; it asks for the `og` variant
  itself. A page with none gets the drawn share card.

The variants are made by a job after an upload, and a request before that is sent to the original, so nothing on a page waits.
A size the page needs and no variant has is a new entry in the config of `Derivatives`, never an address of your own.

## Take one in

An upload goes through the Media resource, which does all of this. Code that opens a picture by another way keeps the same order:

1. **In a peer**: `MishkaCmsCore.Isolated.run/4`. libvips is native code; a broken file ends the whole server, and
   no supervisor catches that. Inside it, first `Inspect.allow_loaders!(:picture)` (jpeg, png, webp, gif, heif), as libvips opens
   far more kinds, some through old libraries. `:logo` adds SVG, and only there: it can name other files.
2. **Measured from the header, before a pixel is decoded**: `Inspect.read/2` refuses more than its `max_pixels`, frames of an
   animation counted, since a small file can open to gigabytes. It answers the size as displayed, after the EXIF turn.
3. **Private things out**: a photo carries where it was taken and by which device. The `media.privacy` setting says how much is
   removed, with `Image.Privacy` behind it; the colour profile and the turn stay. A variant carries no metadata at all.
4. **What it answers is kept on the row**: size, placeholder, dominant colour. No page opens a file.

HEIC needs a libvips built with it (`VIX_COMPILATION_MODE=PLATFORM_PROVIDED_LIBVIPS`, libheif and libde265); ask
`Image.decodes?/1` and tell the person which formats work. AVIF opens anywhere, and is slow to write, so a variant is WebP.

## Make one

`Image` has the call for most of what is found written with Vix:

| For | Call |
|---|---|
| open and shrink in one step | `Image.thumbnail/3`, `fail_on: :truncated` for a stranger's file |
| the size after the turn, the frames | `Image.display_size/1`, `Image.pages/1` |
| into sRGB | `Image.to_colorspace/2` |
| read once, use many times | `Image.copy_memory/1` |
| is there metadata, what is private, take it out | `Image.has_metadata?/1`, `Image.Privacy.scan/1`, `Image.Privacy.remove/2` |
| a text in a box | `Image.Text.text_with_fit/2` |
| round corners, a circle | `Image.rounded/2`, `Image.circle/2` |
| can this build open or write a format | `Image.decodes?/1`, `Image.encodes?/1` |
| write without metadata | `Image.write/3` with `strip_metadata: true` |

Give `Image.thumbnail/3` the path and not an opened picture: libvips then shrinks while it decodes, in a part of the memory. Shrink
before anything else is done.

## Test it

- `config :mishka_cms_core, MishkaCmsCore.Isolated, mode: :inline` in the tests, with one `mode: :peer` test of what only a peer
  gives.
- Make the picture in the test with `Image.new/3` and `Image.write/3`: a wide one, a turned one, one with a location in its EXIF, an
  animation, a truncated one, one over the limit.
- On the page: the address holds `/variants/`, `srcset`, `width`, `height` and `alt` are there, and no answer holds the
  original's address.
