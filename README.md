# googlechart

**Stata wrapper for the Google Charts (Visualization API) library.**

Create a self-contained interactive HTML page, dashboard, or single embeddable iframe from any Stata dataset. The command supports fourteen chart types, native filter dropdowns, animations, an interactive searchable table, and a Pew-style diverging stacked bar.

```stata
* Column chart with animate-on-scroll + Export menu
googlechart poverty_rate, name(region) type(column)             ///
    download datatable animate                                  ///
    title("Texas regions: mean poverty rate")                   ///
    ylabel("Poverty rate (%)")                                  ///
    export("poverty_by_region.html")
```

Open the resulting HTML in any modern browser with internet access.

Live example site here: https://ericabooth.github.io/GoogleChart_Example_Site/ 

---

<img width="1082" height="633" alt="Screenshot 2026-06-29 at 1 02 27 PM" src="https://github.com/user-attachments/assets/06353fc4-0535-44e3-90a4-5a1ebf7e185d" />

`googlechart` is a sibling of [sparkta2](https://github.com/ericabooth/Sparkta2_Example_Site) and does not replace it. Use sparkta2 when you need a fully offline HTML (briefs, embargoed reports, sub-state geography). Use googlechart for live web embeds, dashboards, polished default tooltips, and chart types sparkta2 doesn't cover (combo, bubble-with-Play, animated line, searchable table, geo).

|                            | sparkta2                                                          | googlechart                                                       |
|----------------------------|-------------------------------------------------------------------|-------------------------------------------------------------------|
| **Renderer**               | D3 v7 (bundled inline)                                            | Google Charts (Visualization API)                                 |
| **Network at view time?**  | No (fully offline)                                                | **Yes**: Google's ToS forbids self-hosting `loader.js`           |
| **Chart types**            | bar2, line2, donut, divbar, barrace, hexbin, choropleth (county / district), bivariate, points | column, bar, line, area, combo, pie, donut, scatter, bubble, geo, timeline, **searchable table**, histogram, divbar |
| **Geo resolution**         | Country, state, county, school district                           | Country, US-state level only                                      |
| **Filter controls**        | Custom d3-based filters / sliders                                 | `filters()`: a dropdown or range slider per variable on every chart type, plus a built-in Search box on `type(table)` |

## Supported chart types

`column` `bar` `line` `area` `combo` `pie` `donut` `scatter` `bubble` `geo` `timeline` `table` `histogram` `divbar`

- `divbar` (Pew-style diverging stacked bar) sign-flips the negative-side levels and stacks them with Google's `isStacked`. The neutral level is drawn just right of zero; add `splitcenter` to center it on zero and to have each side darken from the center out. Long row labels auto-wrap to ~50 chars.
- `table` ships with a sticky header, alternating row stripes, and tabular-numeric monospaced cells. Add `tablesearch` for a free-text Search box. The header is sticky whether or not you give `tableheadersticky`, which is accepted for compatibility.
- `pie` / `donut` put the legend below the chart, in the standard 980 x 644 frame; set `width()` and `height()` for a squarer one. Move the legend with `legendpos(top|right|left|none)`; `legendpos()` applies to pie and donut.

## Install

Requires Stata 17 or newer.

The package is self-contained: `googlechart.ado`, the helper ado files, the engine, and the helpfile install together, and it has no external Stata dependencies.

```stata
ssc install googlechart
```

To install the development version from this repository instead:

```stata
net install googlechart, from("https://raw.githubusercontent.com/ericabooth/googlechart-stata-public/main/") replace
help googlechart
```

The package ships `googlechart.pkg` and `stata.toc`, so Stata's installer picks up every file in one call. No manual `adopath` step is needed.

### Choosing a working folder for the output HTML

All `googlechart` commands write their HTML to the path you give in `export()`. The package does not manage a "working directory" of its own; you control where the file is written. A common pattern in scripts:

```stata
local out "`c(pwd)'/charts"
capture mkdir "`out'"
googlechart ... , export("`out'/01_column.html")
```

## Network requirement (read this)

The output HTML loads `https://www.gstatic.com/charts/loader.js` at view time, then fetches per-chart-type packages (corechart, geochart, controls, ...) lazily. This is required by Google's Terms of Service: `loader.js` cannot be self-hosted or bundled into the HTML.

Consequences:

- The HTML contains your data and the package's own drawing code (about 90 KB before the data), but not the Google Charts library, so it won't render without internet access.
- Texas county choropleth / school-district maps are NOT supported by Google's GeoChart (it stops at US-state level). Use sparkta2 for sub-state US geography.

## Colors and the internal house style

Colors come from `scheme()`: `default` (Google Charts' standard series colors, used when you omit the option), `blues`, `reds`, `greens`, `oranges`, `purples`, `rdbu`, `rdylgn`, and `viridis`. Geo charts default to `blues`. Diverging bars always use reds and blues, and `scheme()` does not change them.

The `tx2036style` option and the `tx2036` palette are an internal house style used in the author's own workflows at Texas 2036. They are off unless you ask for them, and you do not need them. With `tx2036style`, the page requests the Montserrat font from Google Fonts; if the font cannot load, the browser uses a system font and the chart still draws. No style files are needed on your computer.

## Quick start

```stata
* Synthetic Texas regions data.
clear
input str10 region float poverty_rate
"North"    14.2
"East"     15.0
"South"    16.2
"West"     16.8
"Central"  18.9
end

googlechart poverty_rate, name(region) type(column)             ///
    download datatable animate                                  ///
    title("Central Texas leads regional poverty rates")         ///
    ylabel("Poverty rate (%)")                                  ///
    export("01_column.html")
```

For a runnable gallery exercising every chart type, see [test_googlechart.do](test_googlechart.do) in this repository. `net install` does not copy it, so download it from here. [test_googlechart_filters.do](test_googlechart_filters.do) writes one `filters()` page per chart type and checks what each page contains.

<img width="1286" height="715" alt="Screenshot 2026-06-29 at 1 02 56 PM" src="https://github.com/user-attachments/assets/88dbb18e-5718-464e-929f-b9e4464da4ce" />

## Changelog

- **0.1.9** (2026-12-19): `type(divbar)` draws the `centerlevel()` level just right of zero by default. In this layout the legend, the data table, and the CSV list the levels left of zero from the center out, and the table and the CSV give their shares as negative numbers. The new `splitcenter` option splits the center level half on each side of zero. `type(geo)` uses the full color ramp of every `scheme()`, so map colors can differ from earlier versions.
- **0.1.8** (2026-11-26): a layout for `type(divbar)` that splits the center level across zero, with colors that darken from the center out and a legend in `levelorder()` (now the `splitcenter` option). The title is drawn once, as the page heading, and is not part of a PNG download.
- **0.1.7** (2026-11-12): the value axis of `bar`, `column`, and `area` charts always includes zero, so bar lengths are proportional to the values.
- **0.1.6** (2026-11-09): `type(timeline)` accepts date-time variables (`%tc`, `%tC`) and weekly, monthly, quarterly, and half-yearly dates, which are drawn from the day their period starts.
- **0.1.5** (2026-11-09): numbers are written at full precision, also under `set dp comma`. `filters()` works with all 14 chart types and with `over()`, `tooltipvars()`, labeled filter variables, and `tablesearch`; the row count, **Download CSV**, and **View data table** follow the filters. Text may contain `$`, backticks, quotation marks, and line breaks. `legendpos()` accepts `none`, and `legendpos()`, `innerradius()`, and `centerlevel()` are checked.
- **0.1.4** (2026-11-08): the default palette is Google Charts' standard colors (geo: blues; divbar: reds and blues). An unknown `scheme()` uses the default with a note. `export()` accepts a leading `~`.
- **0.1.3**: maintenance release.
- **0.1.2**: with `directlabels` on `type(bar)` or `type(column)`, `animate` is turned off with a note. The help file describes the panel data that `time()` needs.
- **0.1.1**:
  - `legendpos(top|right|bottom|left)` places the legend; pie and donut charts use `bottom` by default.
  - `tablesearch` adds a search box above `type(table)`, and `tableheadersticky` keeps the table header in view.
  - `directlabels` draws value labels above the bars of `type(bar)` and `type(column)`.
  - `time(varname)` adds a Play button and a range slider to `type(bubble)`.
  - `animate` fades in `type(pie)` and `type(donut)`.

## Companion book

`googlechart` is used in Chapters 10 and 12 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author and license

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com). 
MIT-licensed (see `LICENSE`). Built atop the Google Charts library; this package is not affiliated with or endorsed by Google.
