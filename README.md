# googlechart

**Stata wrapper for the Google Charts (Visualization API) library.**

Create an interactive HTML page, dashboard, or single embeddable iframe from any Stata dataset. The page loads Google Charts when it opens, so it needs internet access. The command supports fourteen chart types, native filter dropdowns, animations, an interactive searchable table, and a Pew-style diverging stacked bar.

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

<img src="images/bubble_play.png" width="900" alt="A googlechart bubble chart of child poverty and premature death by state, with a year slider and a Play button; the bubbles are colored by whether the uninsured rate is 10 percent or more">

`googlechart` is a sibling of [sparkta2](https://github.com/ericabooth/sparkta2-stata-public) and does not replace it. Use sparkta2 with its `offline` option when the page has to open without internet access (briefs, embargoed reports), and when you need sub-state geography. Use googlechart for live web embeds, dashboards, hover tooltips, and chart types sparkta2 does not draw (combo, bubble-with-Play, animated line, searchable table, geo).

|                            | sparkta2                                                          | googlechart                                                       |
|----------------------------|-------------------------------------------------------------------|-------------------------------------------------------------------|
| **Renderer**               | D3 v7 (in the file with the `offline` option, from a CDN without it) | Google Charts (Visualization API)                                 |
| **Network at view time?**  | No with the `offline` option, yes without it                      | **Yes**: Google's ToS forbids self-hosting `loader.js`           |
| **Chart types**            | bar2, line2, donut, divbar, barrace, hexbin, choropleth (county / district), bivariate, points | column, bar, line, area, combo, pie, donut, scatter, bubble, geo, timeline, **searchable table**, histogram, divbar |
| **Geo resolution**         | Country, state, county, school district                           | Country, US-state level only                                      |
| **Filter controls**        | Custom d3-based filters / sliders                                 | `filters()`: a dropdown or range slider per variable on every chart type, plus a built-in Search box on `type(table)` |

## Supported chart types

`column` `bar` `line` `area` `combo` `pie` `donut` `scatter` `bubble` `geo` `timeline` `table` `histogram` `divbar`

- `divbar` (Pew-style diverging stacked bar) sign-flips the negative-side levels and stacks them with Google's `isStacked`. The neutral level is drawn just right of zero; add `splitcenter` to center it on zero and to have each side darken from the center out. Long row labels auto-wrap to ~50 chars.
- `table` has a sticky header, and its numbers use digits of equal width. Add `tablesearch` for a free-text Search box. The header is sticky whether or not you give `tableheadersticky`, which is accepted for compatibility.
- `pie` / `donut` put the legend below the chart, in the standard 980 x 644 frame; set `width()` and `height()` for a squarer one. Move the legend with `legendpos(top|right|left|none)`; `legendpos()` applies to pie and donut.

## Install

Requires Stata 17 or newer.

`googlechart.ado`, the helper ado files, the engine, and the help file install together, and the package needs no other Stata package.

```stata
ssc install googlechart
```

To install the development version from this repository instead:

```stata
net install googlechart, from("https://raw.githubusercontent.com/ericabooth/googlechart-stata-public/main/") replace
help googlechart
```

### Choosing a working folder for the output HTML

All `googlechart` commands write their HTML to the path you give in `export()`. The package does not manage a "working directory" of its own; you control where the file is written, and an existing file of that name is replaced. A common pattern in scripts:

```stata
local out "`c(pwd)'/charts"
capture mkdir "`out'"
googlechart ... , export("`out'/01_column.html")
```

## Network requirement

The output HTML loads `https://www.gstatic.com/charts/loader.js` at view time, then fetches per-chart-type packages (corechart, geochart, controls, ...). Google's Terms of Service require this: `loader.js` cannot be self-hosted or bundled into the HTML.

Consequences:

- The HTML contains your data and the package's own drawing code (about 90 KB before the data), but not the Google Charts library, so it won't render without internet access.
- Texas county choropleth / school-district maps are NOT supported by Google's GeoChart (it stops at US-state level). Use sparkta2 for sub-state US geography.

## Colors

Colors come from `scheme()`: `default` (Google Charts' standard series colors, used when you omit the option), `blues`, `reds`, `greens`, `oranges`, `purples`, `rdbu`, `rdylgn`, and `viridis`. Geo charts default to `blues`. Diverging bars always use reds and blues, and `scheme()` does not change them.

`help googlechart` also lists an internal house style (`tx2036style`). It is off by default, and you do not need it.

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

<img src="images/diverging_bar.png" width="900" alt="A googlechart diverging bar chart of three made-up survey items: disagreement to the left of zero, agreement to the right, and the neutral answers centered on zero">

## Changelog

- **0.1.13** (2026-12-27): `export()` checks that it does not name the dataset in memory or a Stata file, and the path may contain `$`. The value axis of a `type(combo)` chart with bars or areas includes zero. The data table and the CSV of a `type(divbar)` list each item on one line.
- **0.1.12** (2026-12-27): **Download CSV** writes a header row and each value at full precision, with dates as YYYY-MM-DD. Without `levelorder()`, the levels of a `type(divbar)` keep their sides and colors when `filters()` change. `time()` takes a numeric variable.
- **0.1.11** (2026-12-27): `name()`, `over()`, and `tooltipvars()` write a date variable as YYYY-MM-DD, and line, area, column, and bar charts then use a date axis. `type(divbar)` with an even number of levels and no `centerlevel()` draws half the levels on each side of zero. Axes and tables show the year 2020 rather than 2,020, and codes such as 007 keep their zeros. Lines run in the order of the x axis. A note says when several rows share a category, or when `levelorder()` leaves out a level.
- **0.1.10** (2026-12-25): `type(timeline)` draws every date on the same calendar day in every time zone. Numbers stored as `float` are written with the fewest digits that identify them, so 18.8 is written as 18.8. With `splitcenter`, hover text shows each share without a sign. A range slider for a year shows 2020 rather than 2,020.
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
