{smcl}
{* *! version 0.1.13  2026-12-27}{...}
{vieweralsosee "[G] graph" "help graph"}{...}
{vieweralsosee "sparkta2" "help sparkta2"}{...}
{viewerjumpto "Syntax" "googlechart##syntax"}{...}
{viewerjumpto "Description" "googlechart##description"}{...}
{viewerjumpto "Options" "googlechart##options"}{...}
{viewerjumpto "Chart types" "googlechart##types"}{...}
{viewerjumpto "Examples" "googlechart##examples"}{...}
{viewerjumpto "Network requirement" "googlechart##network"}{...}
{viewerjumpto "Limitations" "googlechart##limitations"}{...}

{title:Title}

{p2colset 5 19 23 2}{...}
{p2col :{cmd:googlechart} {hline 2}}Stata wrapper for the Google Charts (Visualization API) library{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:googlechart} [{it:varlist}] {ifin} {cmd:,} {cmd:type(}{it:type}{cmd:)}
[ {it:type_specific_options} {it:cross-cutting_options} ]
{p_end}

{phang}
{it:type} is one of:
{cmd:column} {cmd:bar} {cmd:line} {cmd:area} {cmd:combo} {cmd:pie} {cmd:donut}
{cmd:scatter} {cmd:bubble} {cmd:geo} {cmd:timeline} {cmd:table} {cmd:histogram} {cmd:divbar}


{marker description}{...}
{title:Description}

{pstd}
{cmd:googlechart} draws an interactive Google Charts chart from a long-form
Stata dataset and writes it to one HTML file.  The page loads Google Charts from
gstatic.com when it opens, so it needs internet access.

{pstd}
Each type draws one numeric variable ({cmd:scatter} and {cmd:bubble} draw two, x
and y).  To draw several series, put them in long form and use {cmd:over()}.

{pstd}
{cmd:googlechart} does not replace sparkta2, which also makes interactive charts
from Stata.  Use {cmd:googlechart} for filter dropdowns and range sliders (see the
{help googlechart##filters:filters() option}), hover tooltips, animation on most
chart types, and the types that sparkta2 does not draw itself: bubble, combo,
timeline, country maps, and a searchable table.  Use sparkta2 when the HTML must
work offline (LaTeX deck handouts, embargoed reports), when you need a map of
Texas counties or school districts, or when you want bivariate or hexbin maps.
With its {cmd:offline} option, sparkta2 writes D3 and TopoJSON into the file.
sparkta2 is on GitHub, not SSC:
https://github.com/ericabooth/sparkta2-stata-public.

{pstd}
{cmd:scheme()} selects one of the built-in palettes ({bf:default}, {bf:blues},
{bf:reds}, {bf:viridis}, and others).  If you omit it, {cmd:googlechart} uses
{bf:default}, Google Charts' standard series colors, except that {cmd:type(geo)}
uses {bf:blues}.  {cmd:type(divbar)} always uses reds and blues and ignores
{cmd:scheme()}.  The {cmd:tx2036style} option and the {bf:tx2036} palette are an
internal house style used in the author's own work.  They are off by default, and
you do not need them; see {help googlechart##technical:Technical notes}.


{marker types}{...}
{title:Chart types}

{synoptset 22 tabbed}{...}
{synopthdr:type}
{synoptline}
{synopt :{cmd:column}}vertical bars; one row per category{p_end}
{synopt :{cmd:bar}}horizontal bars; one row per category{p_end}
{synopt :{cmd:line}}line chart; supports multiple series via {cmd:over()}{p_end}
{synopt :{cmd:area}}filled-area line chart; same data shape as line{p_end}
{synopt :{cmd:combo}}mixed bars + lines / areas via {cmd:combotypes()}{p_end}
{synopt :{cmd:pie}}pie chart; one row per slice{p_end}
{synopt :{cmd:donut}}pie with center hole; {cmd:innerradius()} controls hole size{p_end}
{synopt :{cmd:scatter}}point cloud; two-variable {it:varlist} = (x y){p_end}
{synopt :{cmd:bubble}}like scatter; two-variable {it:varlist}, plus {cmd:sizevar()} and {cmd:over()} for size/color{p_end}
{synopt :{cmd:geo}}country / US-state choropleth; see Limitations{p_end}
{synopt :{cmd:timeline}}Gantt-style swimlanes; {cmd:startvar()}/{cmd:endvar()} required{p_end}
{synopt :{cmd:table}}sortable/paginated HTML table (no chart){p_end}
{synopt :{cmd:histogram}}distribution; one numeric var{p_end}
{synopt :{cmd:divbar}}Pew-style diverging stacked bar for Likert items{p_end}
{synoptline}


{marker options}{...}
{title:Options}

{synoptset 30 tabbed}{...}
{syntab :Data shape}
{synopt :{cmd:name(}{it:varname}{cmd:)}}category / item / region label; see {help googlechart##technical:Technical notes} for dates{p_end}
{synopt :{cmd:over(}{it:varname}{cmd:)}}series / group / color dimension; {cmd:pie}, {cmd:donut}, and {cmd:geo} do not use it, and {cmd:histogram} shows it only in the hover text{p_end}
{synopt :{cmd:level(}{it:varname}{cmd:)}}response level (Likert) for {cmd:divbar}{p_end}
{synopt :{cmd:levelorder(}{it:string}{cmd:)}}pipe-separated explicit level order, without spaces around the pipes; default order of first appearance; a level left out is not drawn, and a note names it{p_end}
{synopt :{cmd:centerlevel(}{it:string}{cmd:)}}centering level for {cmd:divbar} (e.g. Neutral); if omitted, the middle level when the number of levels is odd, and none when it is even (half the levels are then drawn on each side of zero); must be one of the {cmd:levelorder()} entries or, without {cmd:levelorder()}, a value of {cmd:level()} in the data, or {cmd:googlechart} stops with an error{p_end}
{synopt :{cmd:splitcenter}}for {cmd:divbar}, split the {cmd:centerlevel()} share half on each side of zero, darken each side from the center out, and list the legend in {cmd:levelorder()}; by default the center level is drawn just right of zero{p_end}
{synopt :{cmd:startvar(}{it:varname}{cmd:)}}timeline start: a date ({cmd:%td}, {cmd:%tw}, {cmd:%tm}, {cmd:%tq}, {cmd:%th}), a date-time ({cmd:%tc}, {cmd:%tC}), or a four-digit year{p_end}
{synopt :{cmd:endvar(}{it:varname}{cmd:)}}timeline end, in the same forms as {cmd:startvar()}{p_end}
{synopt :{cmd:sizevar(}{it:varname}{cmd:)}}bubble size{p_end}
{synopt :{cmd:tooltipvars(}{it:varlist}{cmd:)}}variables shown as columns in {cmd:type(table)}; the other types do not show them, but the page still contains their values{p_end}

{syntab :Per-type appearance}
{synopt :{cmd:horizontal}}swap column to bar (or accept the bar default){p_end}
{synopt :{cmd:stacked}}stacked instead of grouped{p_end}
{synopt :{cmd:normalize}}with {cmd:stacked}, scale each bar to 100%{p_end}
{synopt :{cmd:directlabels}}values on bars (column/bar, via annotation role); switches pie/donut slice text from value to percentage{p_end}
{synopt :{cmd:innerradius(}{it:#}{cmd:)}}donut hole fraction, greater than 0 and less than 1 (default 0.45){p_end}
{synopt :{cmd:legendpos(}{it:string}{cmd:)}}legend placement for {cmd:pie} and {cmd:donut}: {bf:top} | {bf:right} | {bf:bottom} | {bf:left} | {bf:none}; default {bf:bottom}; the other chart types place their own legend{p_end}
{synopt :{cmd:bucketsize(}{it:#}{cmd:)}}explicit histogram bucket width (default auto){p_end}
{synopt :{cmd:labelwrap(}{it:#}|{bf:none}{cmd:)}}divbar row-label wrap width (default 50 chars; {bf:none} disables){p_end}
{synopt :{cmd:tablesearch}}free-text Search box above {cmd:type(table)}; substring match across all columns{p_end}
{synopt :{cmd:tableheadersticky}}accepted for compatibility; {cmd:type(table)} headers are sticky on scroll whether or not it is given{p_end}
{synopt :{cmd:tablefrozencols(}{it:#}{cmd:)}}accepted for compatibility; it has no effect{p_end}
{synopt :{cmd:time(}{it:varname}{cmd:)}}for {cmd:type(bubble)}: numeric time variable for a Play button and range slider (requires a panel: one row per entity per value of {it:varname}){p_end}
{synopt :{cmd:georegion(}{it:string}{cmd:)}}geo region: {bf:world} | {bf:US} | {bf:150} | etc.{p_end}
{synopt :{cmd:georesolution(}{it:string}{cmd:)}}{bf:countries} | {bf:provinces} | {bf:us-states} (alias for {bf:provinces}){p_end}
{synopt :{cmd:combotypes(}{it:string}{cmd:)}}pipe-separated chart type per series for {cmd:combo}, in the order the series first appear: {bf:bars} | {bf:line} | {bf:area}{p_end}
{synopt :{cmd:combodflt(}{it:string}{cmd:)}}chart type for the series that {cmd:combotypes()} does not list (default {bf:bars}){p_end}

{syntab :Brand + interactivity}
{synopt :{cmd:tx2036style}}{it:internal}: the author's house style (Montserrat font, house colors); off by default{p_end}
{synopt :{cmd:scheme(}{it:string}{cmd:)}}color palette: {bf:default} | {bf:blues} | {bf:reds} | {bf:greens} | {bf:oranges} | {bf:purples} | {bf:rdbu} | {bf:rdylgn} | {bf:viridis}; default {bf:default}{p_end}
{synopt :{cmd:download}}include the Export menu (PNG/SVG); {cmd:type(table)} has no picture to save, so use {cmd:datatable} there for a CSV{p_end}
{synopt :{cmd:datatable}}add CSV download + "View data table" toggle{p_end}
{synopt :{cmd:animate}}draw and animate the chart when it is scrolled into view{p_end}
{synopt :{cmd:downloadpos(}{it:string}{cmd:)}}{bf:side} (default) | {bf:below} | {bf:none}{p_end}
{marker filters}{...}
{synopt :{cmd:filters(}{it:varlist}{cmd:)}}one filter control per variable in the sidebar: a dropdown for a string or value-labeled variable, a low/high range slider for any other numeric variable; works with every {cmd:type()}; see {help googlechart##filtersdetail:Filters}{p_end}

{syntab :Text + layout}
{synopt :{cmd:title(}{it:string}{cmd:)}}{p_end}
{synopt :{cmd:subtitle(}{it:string}{cmd:)}}{p_end}
{synopt :{cmd:note(}{it:string}{cmd:)}}page-foot attribution{p_end}
{synopt :{cmd:xlabel(}{it:string}{cmd:)}}x-axis title (on {cmd:type(bar)}, the title of the vertical category axis){p_end}
{synopt :{cmd:ylabel(}{it:string}{cmd:)}}y-axis title (on {cmd:type(bar)}, the title of the horizontal value axis){p_end}
{synopt :{cmd:namelabel(}{it:string}{cmd:)}}override the category-column display name (not used by {cmd:scatter}, {cmd:bubble}, {cmd:geo}, {cmd:timeline}, {cmd:table}, and {cmd:histogram}){p_end}
{synopt :{cmd:valuelabel(}{it:string}{cmd:)}}override the value-column display name ({cmd:pie}, {cmd:donut}, and {cmd:geo} only){p_end}
{synopt :{cmd:width(}{it:#}{cmd:)}} default 980{p_end}
{synopt :{cmd:height(}{it:#}{cmd:)}} default 644{p_end}

{syntab :Output}
{synopt :{cmd:export(}{it:path}{cmd:)}}output HTML path; default {bf:googlechart_{it:type}.html} in cwd; an existing file is replaced, but not the dataset in memory or a file that ends in {bf:.dta}, {bf:.do}, or {bf:.ado}{p_end}
{synopt :{cmd:noopen}}accepted for compatibility; {cmd:googlechart} never opens a browser and only prints a clickable link{p_end}
{synoptline}


{marker filtersdetail}{...}
{title:Filters}

{pstd}
{cmd:filters(}{it:varlist}{cmd:)} adds one control per variable to the
sidebar, under {bf:Filters}.  A string variable, or a numeric variable with a
value label, gets a dropdown: {bf:All} plus each value (strings in sorted
order; labeled values in the order of their codes).  Any other numeric
variable gets two sliders, low and high, that step through the values present.
To get a dropdown for a numeric variable such as {it:year}, give it a value
label or make a string copy.

{pstd}
{cmd:filters()} works with all chart types.  When a control changes, the page
draws the chart again from the rows that pass all the controls, so {cmd:over()}
series, {cmd:divbar} levels, histogram buckets, and pie slices are computed from
the filtered rows.  A filter variable does not have to be one of the plotted
variables.  On {cmd:type(table)} it is not shown as a column unless you also list
it in {cmd:tooltipvars()}.

{pstd}
A row whose filter value is missing is shown only while that control is at
{bf:All} (or the full range).  With more than one control, a {bf:Reset filters}
button returns them all to {bf:All}.  If no row passes, the chart area shows a
message to that effect.

{pstd}
Bar, column, line, area, and combo charts draw one value per category (and per
{cmd:over()} series).  If several rows share a category, the chart shows the last
of them, so choose filters that narrow each category to one row.  For example,
for data with one row per region, sector, and year, use
{cmd:name(region) over(sector) filters(year)} and set the year range to a single
year.  {cmd:googlechart} prints a note when the plotted rows repeat a
{cmd:name()}/{cmd:over()} combination, with or without {cmd:filters()}; for
{cmd:type(divbar)}, the note is about {cmd:name()}/{cmd:level()}.  Pie and donut
charts draw a slice for every row, and combine slices under 0.5% of the total
into a slice named Other.

{pstd}
The row count under the sidebar reads {it:n} {bf:of} {it:N} {bf:rows}.
{bf:Download CSV} and {bf:View data table} contain the data behind the chart as it
is currently filtered, not all rows; for {cmd:type(table)} they contain the rows
on screen after the filters and the Search box.  For {cmd:type(divbar)} without
{cmd:splitcenter}, they list the levels left of zero as negative numbers.  The CSV
has a header row, all rows, and the values at full precision, with dates as
YYYY-MM-DD.  The table on the page shows at most the first 500 rows and rounds
numbers to three decimals.  PNG and SVG export the chart as drawn.

{pstd}
A series or slice keeps its color when others are filtered out (except on
{cmd:type(bubble)}).  {cmd:animate} applies only to the first draw.

{pstd}
You can use {cmd:filters()} and {cmd:tablesearch} together on {cmd:type(table)}.
The filters narrow the rows, the Search box narrows them further, and the search
text is kept when a filter changes.  On {cmd:type(bubble)} with {cmd:time()}, the
Play slider stays above the chart and plays through the filtered rows.


{marker network}{...}
{title:Network requirement}

{pstd}
{cmd:googlechart} needs Stata 17 or later.

{pstd}
The output HTML needs internet access when someone opens it.  The file contains
the data and the package's own drawing code (about 90 KB before the data), but
not the Google Charts library.  The browser loads the library from
https://www.gstatic.com/charts/loader.js and then fetches the packages for the
chart type (corechart, controls, geochart, timeline, ...).  Google's Terms of
Service require this: the loader.js code may not be self-hosted or bundled into
your output.

{pstd}
If the page must work offline, use {help sparkta2} with its {cmd:offline} option.


{marker limitations}{...}
{title:Limitations}

{phang}{cmd:type(geo)} cannot draw US areas smaller than a state.  Google's GeoChart
does not support county FIPS codes, school-district shapes, or custom GeoJSON.
For a map of Texas counties or school districts, use sparkta2.{p_end}

{phang}Google Charts has no diverging bar chart.  {cmd:type(divbar)} gives the
levels on the negative side a negative sign and stacks them with Google's
{cmd:isStacked}.  The {cmd:centerlevel()} level is drawn just right of zero, or
split across zero with {cmd:splitcenter}.  Without {cmd:splitcenter}, the level
next to the center on the left gets the darkest red, so Disagree is darker than
Strongly disagree.  The axis shows absolute values, so readers see
"40%, 20%, 0%, 20%, 40%" and no negative numbers on the left half.{p_end}

{phang}{cmd:animate} does not animate all chart types.  Google Charts animates
column, bar, line, area, combo, scatter, histogram, and diverging bar charts, and
bubble charts without {cmd:time()}.  {cmd:pie} and {cmd:donut} fade in and scale
up instead.  For {cmd:geo}, {cmd:timeline}, and {cmd:table}, {cmd:animate} only
delays the drawing until the chart scrolls into view.{p_end}

{phang}Google's isHtml tooltips disable PNG export.  The package does not turn
them on, so PNG export works on all corechart types.{p_end}

{phang}{cmd:animate} and {cmd:directlabels} cannot be used together on
{cmd:type(bar)} and {cmd:type(column)}.  {cmd:directlabels} adds an annotation
column, and with that column Google Charts gives an error on
{cmd:animation.startup} and leaves the chart blank.  If you specify both options
on these types, {cmd:googlechart} drops {cmd:animate} and prints a note.{p_end}

{phang}{cmd:time(}{it:varname}{cmd:)} on {cmd:type(bubble)} needs panel data in
long form: one row per entity per time value (e.g. 51 states {c 215} 10 years =
510 rows).  The chart moves one bubble per entity through the values of
{it:varname}.  With a single cross-section there is only one frame, and nothing
moves.{p_end}

{phang}There is no PDF export.  Use your browser's File > Print to save the
chart as PDF; a print stylesheet in the HTML hides the controls panel and prints
only the chart card.{p_end}


{marker examples}{...}
{title:Examples}

{phang}The do-file {bf:test_googlechart.do} draws every chart type.  It is in the
package's GitHub repository
(https://github.com/ericabooth/googlechart-stata-public), and {cmd:net install}
does not copy it.  Each example below writes its HTML file to the current working
directory.{p_end}


{dlgtab:Examples with data installed with Stata}

{phang}{cmd}sysuse uslifeexp, clear{p_end}
{phang}{cmd}googlechart le year, type(line) title("US life expectancy") export("line.html"){p_end}
{phang}{cmd}sysuse auto, clear{p_end}
{phang}{cmd}googlechart weight mpg, type(scatter) over(foreign) xlabel("Weight (lbs.)") ylabel("MPG") export("scatter.html"){p_end}
{phang}{cmd}googlechart mpg, type(histogram) bucketsize(5) filters(foreign) export("histogram.html"){p_end}
{phang}{cmd}googlechart, type(table) tooltipvars(make price mpg foreign) tablesearch datatable export("table.html"){p_end}
{phang}{cmd}sysuse census, clear{p_end}
{phang}{cmd}generate code = "US-" + state2{p_end}
{phang}{cmd}googlechart medage, name(code) type(geo) georegion("US") georesolution("us-states") export("geo.html"){p_end}

{phang}The examples that follow show more options.  Their variable names
({it:poverty_rate}, {it:region}, and others) stand for variables in your own
data; {bf:test_googlechart.do} creates data for charts of these types.{p_end}


{dlgtab:1. Column chart: mean poverty by region}

{phang}{cmd}collapse (mean) poverty_rate, by(region){p_end}
{phang}{cmd}googlechart poverty_rate, name(region) type(column) ///{p_end}
{phang}{cmd}    download datatable animate                      ///{p_end}
{phang}{cmd}    title("Texas regions: mean poverty rate")       ///{p_end}
{phang}{cmd}    ylabel("Poverty rate (%)")                      ///{p_end}
{phang}{cmd}    export("01_column.html"){p_end}


{dlgtab:2. Bar (horizontal) with filters}

{phang}{cmd}googlechart poverty_rate, name(region) type(bar)                ///{p_end}
{phang}{cmd}    over(year) filters(year urban)                              ///{p_end}
{phang}{cmd}    download datatable downloadpos(below)                       ///{p_end}
{phang}{cmd}    title("Poverty by region -- filter by year / urbanisation") ///{p_end}
{phang}{cmd}    export("02_bar_filters.html"){p_end}


{dlgtab:3. Multi-series line + animate-on-scroll}

{phang}{cmd}googlechart y yr, over(region) type(line)       ///{p_end}
{phang}{cmd}    download datatable animate                  ///{p_end}
{phang}{cmd}    xlabel("Year") ylabel("% meeting standard") ///{p_end}
{phang}{cmd}    title("Texas regions: trend 2018-2024")     ///{p_end}
{phang}{cmd}    export("03_line.html"){p_end}


{dlgtab:4. Donut chart (legend below)}

{phang}{cmd}googlechart enrollment, name(sector) type(donut)      ///{p_end}
{phang}{cmd}    innerradius(0.5) directlabels animate             ///{p_end}
{phang}{cmd}    download datatable downloadpos(below)             ///{p_end}
{phang}{cmd}    title("Texas postsecondary enrollment by sector") ///{p_end}
{phang}{cmd}    width(640) height(540)                            ///{p_end}
{phang}{cmd}    export("04_donut.html"){p_end}

{phang}By default, pie and donut charts have the legend below the chart.  The frame is
980x644 unless you change it; {cmd:width(640) height(540)}, as here, makes the card
fit the chart.
Pass {cmd:legendpos(right)} to put the legend at the right.{p_end}


{dlgtab:5. Bubble chart: 3+ variable comparison}

{phang}The first variable is drawn on the x axis and the second on the y axis.{p_end}

{phang}{cmd}googlechart poverty_rate life_expect, name(county)             ///{p_end}
{phang}{cmd}    over(region_name) sizevar(pop_thou)                        ///{p_end}
{phang}{cmd}    type(bubble) download datatable animate                    ///{p_end}
{phang}{cmd}    title("Life expectancy vs poverty rate; bubble = pop")     ///{p_end}
{phang}{cmd}    xlabel("Poverty rate (%)") ylabel("Life expectancy (yrs)") ///{p_end}
{phang}{cmd}    export("05_bubble.html"){p_end}


{dlgtab:6. Combo chart: bars + overlay line}

{phang}{cmd}googlechart value, name(year) over(metric) type(combo) ///{p_end}
{phang}{cmd}    combodflt(bars) combotypes("bars|bars|line")       ///{p_end}
{phang}{cmd}    download datatable                                 ///{p_end}
{phang}{cmd}    title("Bars + overlay line via combotypes()")      ///{p_end}
{phang}{cmd}    export("06_combo.html"){p_end}


{dlgtab:7. Geo chart: US state choropleth}

{phang}Only country and US-state level are supported.{p_end}
{phang}{cmd}googlechart value, name(state_code) type(geo)  ///{p_end}
{phang}{cmd}    georegion("US") georesolution("us-states") ///{p_end}
{phang}{cmd}    download datatable                         ///{p_end}
{phang}{cmd}    title("US states -- example metric")       ///{p_end}
{phang}{cmd}    export("07_geo.html"){p_end}


{dlgtab:8. Timeline: Gantt-style swimlanes}

{phang}{cmd}* Data: one row per session, with name(=row), startvar, endvar.{p_end}
{phang}{cmd}googlechart, type(timeline) name(session_label) ///{p_end}
{phang}{cmd}    startvar(date_start) endvar(date_end)       ///{p_end}
{phang}{cmd}    download datatable                          ///{p_end}
{phang}{cmd}    title("Texas legislative session timeline") ///{p_end}
{phang}{cmd}    export("08_timeline.html"){p_end}


{dlgtab:9. Table: searchable, with sticky header}

{phang}{cmd:tablesearch} adds a free-text Search box above the table.  As you
type, the table keeps the rows in which any column contains the text, and the row
count next to the box is updated.  The header row stays visible while you scroll a
long table; {cmd:type(table)} needs no option for this.{p_end}

{phang}{cmd}googlechart, type(table)                                     ///{p_end}
{phang}{cmd}    tooltipvars(region poverty_rate uninsured_rate pop_thou) ///{p_end}
{phang}{cmd}    tablesearch                                              ///{p_end}
{phang}{cmd}    datatable                                                ///{p_end}
{phang}{cmd}    title("Texas regions: searchable data table")            ///{p_end}
{phang}{cmd}    export("09_table.html"){p_end}

{phang}To add sidebar filters, add for example {cmd:filters(region_n urban)}.
The Search box then searches the rows that pass the filters.  See
{help googlechart##filtersdetail:Filters}.{p_end}


{dlgtab:10. Diverging stacked bar (Pew-style Likert)}

{phang}{cmd}* Long form: name = item, level = response, varlist = share %.{p_end}
{phang}{cmd}googlechart share, name(q) level(response) type(divbar)                   ///{p_end}
{phang}{cmd}    levelorder("Strongly disagree|Disagree|Neutral|Agree|Strongly agree") ///{p_end}
{phang}{cmd}    centerlevel(Neutral)                                                  ///{p_end}
{phang}{cmd}    download datatable downloadpos(below)                                 ///{p_end}
{phang}{cmd}    title("Texans on K-12 and higher-ed policy")                          ///{p_end}
{phang}{cmd}    width(1100) height(640)                                               ///{p_end}
{phang}{cmd}    export("10_divbar.html"){p_end}


{dlgtab:11. Combine multiple charts on one page (dashboard)}

{phang}{cmd}* The sparkta2 dashboard composer works on any HTML files,{p_end}
{phang}{cmd}* including googlechart outputs.  Pass the file basenames:{p_end}
{phang}{cmd}sparkta2_dashboard,                                                   ///{p_end}
{phang}{cmd}    files("01_column.html 03_line.html 04_donut.html 10_divbar.html") ///{p_end}
{phang}{cmd}    titles("Column|Line|Donut|Divbar")                                ///{p_end}
{phang}{cmd}    heights("680")                                                    ///{p_end}
{phang}{cmd}    title("googlechart demo gallery")                          ///{p_end}
{phang}{cmd}    export("gallery.html"){p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:googlechart} stores the following in {cmd:r()}:

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt :{cmd:r(n_rows)}}number of data rows written to the HTML payload{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt :{cmd:r(export)}}path of the HTML file written{p_end}
{synopt :{cmd:r(type)}}chart type rendered{p_end}
{p2colreset}{...}


{marker technical}{...}
{title:Technical notes}

{dlgtab:House style}

{pstd}
{cmd:tx2036style} and {cmd:scheme(tx2036)} apply the house style the author uses at
Texas 2036.  Both are internal and off by default.  With {cmd:tx2036style}, the
page requests the Montserrat font from Google Fonts when it opens; if that font
cannot load (offline or blocked), the browser uses a system font and the chart
still draws.  You do not need any style files on your computer, and the house
style cannot stop a chart made without {cmd:tx2036style}.

{dlgtab:Mata function}

{pstd}
To copy the chart data and the drawing code into the page
without running an operating-system command, {cmd:googlechart} defines one
Mata function, {cmd:_googlechart_appendbytes()}, in the file
{cmd:googlechart_appendfile.ado}.  Stata keeps a function defined in an
ado-file private to that file, so it does not replace, and is not replaced by,
a Mata function of the same name from another package or from your own
session, and {cmd:mata clear} does not remove it.  A file with the same name can
cause a conflict: if another package installed its own
{cmd:googlechart_appendfile.ado} earlier on your {help adopath}, Stata would run
that file instead.  {cmd:which googlechart_appendfile} shows which copy Stata
uses.

{dlgtab:Numbers and text in the page}

{pstd}
Numbers are written at full precision: a {cmd:float} variable at float precision
(so 14.2 is written as 14.2), and other numeric types so the value reads back
exactly (for example, an ID of 123456790 or a total of 2.4e12 is written in
full).  The page always uses a "." decimal point, whatever the {cmd:set dp}
setting.  String values, value
labels and variable labels are written as they are: {bf:$} and {bf:`} in the data are
not treated as macros, and quotes, line breaks, tabs and {bf:</} are escaped
so the page still draws.  In {cmd:title()}, {bf:<} and {bf:>} are shown as
text; {cmd:subtitle()} and {cmd:note()} may contain HTML markup.

{pstd}
{cmd:type(table)} reads markup in string values as HTML, so a value such as
{bf:<NA>} is not visible in the page.

{dlgtab:Dates}

{pstd}
In {cmd:name()}, {cmd:over()}, and {cmd:tooltipvars()}, a date is written
as YYYY-MM-DD; a weekly to half-yearly date is written as the first day of its
period, and a business date ({cmd:%tb}) as its number.  A line, area, column, or
bar chart then has a date axis.  In {cmd:time()} and {cmd:filters()}, a date is its
underlying number, so use a year, or a string copy in {cmd:filters()}.  Whole
numbers from 1500 to 2200 on the axis of {cmd:name()} and in {cmd:type(table)} are
shown as years, without a thousands separator.

{dlgtab:Paths}

{pstd}
Give {cmd:export()} a full path.  {cmd:googlechart} expands a leading {bf:~}
itself, but operating systems and Stata versions treat {bf:~} differently, so a
full path is safer.


{title:Companion book}

{pstd}
{cmd:googlechart} is used in Chapters 10 and 12 of:{p_end}

{phang}
Booth, E. A., and E. Teas.  January 2027.
{it:Applied Program Evaluation Using Stata: A Practical Workflow from Data to}
{it:Deliverables}.  Austin, TX: Applied Evidence Press.
{browse "https://ericabooth.github.io/applied-evaluation-stata/"}{p_end}


{title:Author and acknowledgements}

{pstd}
googlechart is by Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com), 2026.  Built atop Google Charts
(https://developers.google.com/chart) which is the property of Google LLC
and is subject to the Google Charts Terms of Service.  This package is
not affiliated with or endorsed by Google.

{pstd}
The file layout, brand defaults, Export menu, animation on scroll, and dashboard
composer follow those of {help sparkta2}.{p_end}
