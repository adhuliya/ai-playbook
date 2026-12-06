// Shared Typst styles. Import `apply` and use `#show: apply`.
// Do not `#include` this file: set/show rules in an included file do not
// style content that follows the include in the parent document.
//
// Colors and fonts come from theme/tokens.typ — change tokens there, not here.

#import "theme/tokens.typ": *

/// Best-fit scale for a figure body (diagram or image).
///
/// Logic:
/// 1. Measure the body's natural size.
/// 2. Target width = `width` of the available layout (default full text width).
/// 3. Scale uniformly so the body meets that width (grow or shrink).
/// 4. If the scaled height would exceed `max-height` of the page content
///    area, shrink further so height wins (still uniform).
/// 5. `upscale: false` caps the factor at 100% (bitmaps that should not
///    be blown up). Diagrams usually leave `upscale: true`.
#let fit-box(
  body,
  width: 100%,
  max-height: 48%,
  upscale: true,
) = layout(size => {
  let natural = measure(body)
  if natural.width == 0pt or natural.height == 0pt {
    body
  } else {
    let resolve(dim, total) = {
      if type(dim) == ratio {
        dim * total
      } else if type(dim) == relative {
        dim.ratio * total + dim.length
      } else {
        dim
      }
    }
    let target-w = resolve(width, size.width)
    let target-h = resolve(max-height, size.height)
    let factor = target-w / natural.width
    if natural.height * factor > target-h {
      factor = target-h / natural.height
    }
    if not upscale {
      factor = calc.min(factor, 1.0)
    }
    scale(reflow: true, factor * 100%, body)
  }
})

/// Raster/vector file: same best-fit, but no upscale by default.
#let fit-image(path, width: 100%, max-height: 40%, upscale: false, ..args) = {
  fit-box(
    image(path, ..args),
    width: width,
    max-height: max-height,
    upscale: upscale,
  )
}

/// True when every column is the same pure ratio/relative share (Pandoc
/// equal-% pipe tables). Custom mixes and `fr` tracks stay untouched.
#let _table-equal-split(cols) = {
  if type(cols) != array or cols.len() == 0 { return false }
  let n = cols.len()
  let ratios = ()
  for c in cols {
    if type(c) == ratio {
      ratios.push(float(c))
    } else if type(c) == relative {
      if c.length != 0pt { return false }
      ratios.push(float(c.ratio))
    } else {
      return false
    }
  }
  let expected = 1.0 / n
  ratios.all(r => calc.abs(r - expected) < 0.01)
}

#let apply(body) = {
  // Tables: prefer content-sized columns. Pandoc `columns: N` already
  // becomes `(auto,) * N`. Pandoc equal-% splits (`33.33%` × N) make
  // sparse columns look wide and starve dense ones — rewrite those to
  // `(auto,) * N`. For custom fractions use a `{=typst}` table, e.g.
  // `columns: (auto, 1.2fr, 2fr)`, when Markdown alone is weak.
  set table(
    inset: 6pt,
    stroke: 0.45pt + rule,
    fill: (_, y) => if y == 0 { surface } else { none },
  )
  show table: it => {
    let cols = it.columns
    let n = if type(cols) == array {
      cols.len()
    } else if type(cols) == int {
      cols
    } else {
      1
    }
    if _table-equal-split(cols) {
      table(
        columns: (auto,) * n,
        inset: it.inset,
        stroke: it.stroke,
        fill: it.fill,
        align: it.align,
        ..it.children,
      )
    } else {
      it
    }
  }
  // Header: bold + surface fill for scanability; ink (not navy) so it
  // does not match section-title navy-semibold.
  show table.cell.where(y: 0): set text(weight: "bold", fill: ink)

  // Long tokens (ids, paths, ~40+ function names): break/wrap in-cell.
  show table.cell: cell => {
    show regex("[A-Za-z0-9./_-]{20,}"): it => it.text.clusters().join(sym.zws)
    cell
  }

  show raw: set text(font: font-mono, size: 8.5pt)

  // Inline code chip: light fill, ~2pt radius, ~3pt x-inset; no y-outset
  // (y-outset painted over adjacent lines without taking layout space).
  show raw.where(block: false): it => {
    let chip = if it.text.len() >= 20 {
      text(font: font-mono, size: 8.5pt, it.text.clusters().join(sym.zws))
    } else {
      it
    }
    box(
      fill: surface,
      inset: (x: 3pt, y: 0pt),
      radius: 2pt,
      chip,
    )
  }

  // Do not style raw.line with box(width: 100%) under a document
  // `#set par(justify: true)`: each line becomes its own paragraph and
  // inherits large par.spacing. Number lines by iterating `it.lines`.
  show raw.where(block: true): it => {
    // Tight leading: 0.55em matched body text; 0.45em reads like an IDE.
    set par(leading: 0.45em, spacing: 0pt, justify: false)
    set align(left)
    block(
      width: 100%,
      fill: surface,
      stroke: 0.45pt + rule,
      inset: (x: 6pt, y: 5pt),
      radius: 3pt,
    )[
      #for line in it.lines {
        box(width: 100%)[
          #box(
            width: 2.0em,
            align(right, text(fill: muted, size: 7.5pt)[#line.number]),
          )
          #h(0.55em)
          #line.body
        ]
      }
    ]
  }

  body
}
