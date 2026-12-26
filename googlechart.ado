*! googlechart v0.1.13  2026-12-27
* Versions
*   0.1.13 2026-12-27  export() checks that it does not name the dataset in memory;
*                      the value axis of combo charts includes zero; the divbar
*                      data table and CSV list each item on one line
*   0.1.12 2026-12-27  the CSV download has a header row and full-precision values;
*                      without levelorder(), the levels of a divbar keep their
*                      sides and colors when filters() change
*   0.1.11 2026-12-27  name() and tooltipvars() write dates as YYYY-MM-DD; divbar
*                      without a center level puts half the levels on each side of
*                      zero; axes and tables show the year 2020, not 2,020; codes
*                      such as 007 keep their zeros
*   0.1.10 2026-12-25  timeline dates are the same calendar day in every time
*                      zone; float values are written with the fewest digits
*                      that identify them; splitcenter hover text shows shares
*                      without a sign; year sliders show 2020, not 2,020
*   0.1.9  2026-12-19  type(divbar) draws the center level just right of zero by
*                      default; splitcenter splits it across zero; type(geo)
*                      uses the full color ramp of every scheme()
*   0.1.8  2026-11-26  divbar layout with the center level split across zero; the
*                      title is drawn once, as the page heading
*   0.1.7  2026-11-12  the value axis of bar, column, and area charts always
*                      includes zero
*   0.1.6  2026-11-09  timeline accepts date-times and weekly to half-yearly dates
*   0.1.5  2026-11-09  numbers at full precision; filters() for every type();
*                      text may contain $, quotes, and line breaks
*   0.1.4  2026-11-08  default palette is Google Charts' standard colors; leading
*                      ~ in export()
*! Stata wrapper for the Google Charts (Visualization API) library.
*!
*! SIBLING to sparkta2 -- different use case, not a replacement.
*! Trade-off:
*!   - with its offline option, sparkta2 writes d3 and topojson into
*!     the file, so the HTML works offline.
*!   - googlechart uses Google Charts CDN (https://www.gstatic.com);
*!     HTML requires network at view time per Google ToS.  In return:
*!     14 native chart types, interactive filters (filters()) on every
*!     type, native animations, hover tooltips.
*!
*! Authorship: Eric Booth, Texas 2036.  Built atop Google Charts
*! (https://developers.google.com/chart) -- not affiliated with Google.
*!
*! Supported types (v0.1):
*!   column, bar, line, area, combo, pie, donut, scatter, bubble, geo,
*!   timeline, table, histogram, divbar.
*!
*! Common features (apply to most types):
*!   tx2036style    INTERNAL: the authors' house style (off by default)
*!   download       Export menu (PNG/SVG)
*!   datatable      View data table + CSV download
*!   animate        IntersectionObserver-gated initial draw
*!   filters()      Filter dropdowns / range sliders (every type)
*!   downloadpos    side (default) | below | none

program define googlechart, rclass
    version 17.0

    syntax [varlist(numeric default=none)] [if] [in], TYPE(string) [ ///
        NAME(varname)                                              ///
        OVER(varname)                                              ///
        LEVel(varname)                                             ///
        LEVELORDer(string)                                         ///
        CENTERlevel(string)                                        ///
        SPLITcenter                                                ///
        TIME(varname numeric)                                      ///
        STARTvar(varname)                                          ///
        ENDvar(varname)                                            ///
        SIZEvar(varname numeric)                                   ///
        HORIzontal                                                 ///
        STACKed                                                    ///
        NORMAlize                                                  ///
        DIRECTlabels                                               ///
        SCHEME(string)                                             ///
        TX2036style                                                ///
        DOWNload                                                   ///
        DATATable                                                  ///
        ANIMate                                                    ///
        DOWNLOADPos(string)                                        ///
        FILTERS(varlist)                                           ///
        TOOLTIPvars(varlist)                                       ///
        TITLE(string) SUBtitle(string) NOTE(string)                ///
        XLABel(string) YLABel(string)                              ///
        NAMELabel(string) VALUELabel(string)                       ///
        LABELWRap(string)                                          ///
        LEGENDPos(string)                                          ///
        TABLESEArch                                                ///
        TABLEHEAdersticky                                          ///
        TABLEFRozencols(integer 0)                                 ///
        GEOREGion(string) GEORESolution(string)                    ///
        COMBOTypes(string) COMBODflt(string)                        ///
        INNERradius(real 0.45)                                     ///
        BUCKETSize(real 0)                                         ///
        WIDTH(integer 980) HEIGHT(integer 644)                     ///
        EXPORT(string) NOOPEN                                      ///
    ]

    marksample touse, novarlist

    local type = lower("`type'")
    local _valid_types "column bar line area combo pie donut scatter bubble geo timeline table histogram divbar"
    if !`:list type in _valid_types' {
        display as error "googlechart: type(`type') not recognised."
        display as error "  Valid: `_valid_types'"
        exit 198
    }

    * Validation of feature flags
    local is_tx2036st   = cond("`tx2036style'"  != "", 1, 0)
    local is_download   = cond("`download'"     != "", 1, 0)
    local is_datatable  = cond("`datatable'"    != "", 1, 0)
    local is_animate    = cond("`animate'"      != "", 1, 0)
    local is_stacked    = cond("`stacked'"      != "", 1, 0)
    local is_normalize  = cond("`normalize'"    != "", 1, 0)
    local is_directlbl  = cond("`directlabels'" != "", 1, 0)
    local is_splitc     = cond("`splitcenter'" != "", 1, 0)
    local is_tblsearch  = cond("`tablesearch'"   != "", 1, 0)
    local is_tblsticky  = cond("`tableheadersticky'" != "", 1, 0)

    * Guard: on a bar/column chart, directlabels adds an annotation-role
    * column, and Google Charts throws on animation.startup when that column
    * is present -- the chart then renders blank.  The two options are
    * mutually exclusive here, so drop animate and tell the user rather than
    * emit a page that silently fails to draw.
    if `is_animate' & `is_directlbl' & inlist("`type'","bar","column") {
        display as text "googlechart: animate is incompatible with directlabels on " ///
            "type(`type') (Google Charts errors on the annotation column); ignoring animate."
        local is_animate = 0
    }

    local legendpos = lower(strtrim(`"`macval(legendpos)'"'))
    if `"`macval(legendpos)'"' != "" {
        local _vl "top right bottom left none"
        if !`:list legendpos in _vl' {
            display as error `"googlechart: legendpos(`macval(legendpos)') -- valid: top | right | bottom | left | none"'
            exit 198
        }
    }

    if !(`innerradius' > 0 & `innerradius' < 1) {
        display as error "googlechart: innerradius(`innerradius') must be greater than 0 and less than 1 (the hole's share of the radius)"
        exit 198
    }

    * centerlevel() names one of the divbar levels.  When levelorder() is
    * given, check it against that list now; otherwise check it against the
    * levels found in the data once the rows are read.
    local _chk_center 0
    local _clhit 0
    if "`type'" == "divbar" & `"`macval(centerlevel)'"' != "" {
        if `"`macval(levelorder)'"' != "" {
            mata: st_local("_clok", strofreal(strpos("|" + st_local("levelorder") + "|", "|" + st_local("centerlevel") + "|") > 0))
            if !`_clok' {
                display as error `"googlechart: centerlevel(`macval(centerlevel)') is not one of the levels in levelorder(`macval(levelorder)')"'
                exit 198
            }
        }
        else {
            local _chk_center 1
            mata: st_local("_jcl", _gc_jstr(st_local("centerlevel")))
            local _clhit 0
        }
    }

    if "`downloadpos'" == "" local downloadpos "side"
    local downloadpos = lower("`downloadpos'")
    local _vd "side below none"
    if !`:list downloadpos in _vd' {
        display as error "googlechart: downloadpos(`downloadpos') -- valid: side | below | none"
        exit 198
    }

    * Default palette.  The authors' house palette (tx2036) is used only when
    * tx2036style or scheme(tx2036) asks for it; everyone else gets Google
    * Charts' standard colors, a sequential ramp for maps, and a diverging
    * pair for Likert bars.
    if "`scheme'" == "" {
        if `is_tx2036st'               local scheme "tx2036"
        else if "`type'" == "divbar"   local scheme "rdbu"
        else if "`type'" == "geo"      local scheme "blues"
        else                           local scheme "default"
    }
    local scheme = lower("`scheme'")
    local _known "default tx2036 blues reds greens oranges purples rdbu rdylgn viridis"
    if !`: list scheme in _known' {
        display as text "googlechart: note: scheme(`scheme') is not a built-in palette; using scheme(default)."
        local scheme "default"
    }

    * For BAR type, the user often expects HORIZONTAL.  Google Charts'
    * BarChart class IS horizontal; ColumnChart is vertical.  Resolve here.
    local _engine_type "`type'"
    if "`type'" == "column" & "`horizontal'" != "" local _engine_type "bar"
    if "`type'" == "bar"    & "`horizontal'" == "" {
        * Bar in googlechart means horizontal by convention.
        * No change needed.
    }

    * Per-type required-input checks (kept minimal so the engine can
    * surface its own errors when something's off)
    local nvar : word count `varlist'
    local _v1 : word 1 of `varlist'
    local _v2 : word 2 of `varlist'

    * When user calls `googlechart y x, over(series) type(line|area|combo)'
    * with 2 numeric vars and no explicit name(), treat _v2 as the category
    * dimension (x-axis) and _v1 as the value.  Without this, the engine
    * gets every row with name="" and reshapes them onto a single x slot.
    if (inlist("`type'","line","area","combo")) & (`nvar' == 2) & ("`name'" == "") {
        local name "`_v2'"
        local _v2 ""
        local nvar = 1
        display as txt "googlechart: type(`type') with two vars + no name() -- using `name' as the x-axis category."
    }

    * String inlist() caps at ~10 args -- split.
    if inlist("`type'","column","bar","line","area","combo") | ///
       inlist("`type'","pie","donut","geo","histogram","divbar") {
        if `nvar' < 1 {
            display as error "googlechart: type(`type') requires at least one numeric var"
            exit 198
        }
    }
    if inlist("`type'","scatter","bubble") {
        if `nvar' < 2 {
            display as error "googlechart: type(`type') requires two numeric vars (x y)"
            exit 198
        }
    }
    if "`type'" == "divbar" {
        if "`level'" == "" {
            display as error "googlechart: type(divbar) requires level(varname)"
            exit 198
        }
        if "`name'" == "" {
            display as error "googlechart: type(divbar) requires name(varname) -- the item label"
            exit 198
        }
    }
    if "`type'" == "timeline" {
        if "`startvar'" == "" | "`endvar'" == "" {
            display as error "googlechart: type(timeline) requires startvar() and endvar()"
            exit 198
        }
        if "`name'" == "" {
            display as error "googlechart: type(timeline) requires name(varname) -- the row label"
            exit 198
        }
        * A number without a date format can only be a four-digit year.
        foreach _w in startvar endvar {
            capture confirm numeric variable ``_w''
            if _rc {
                display as error "googlechart: `_w'(``_w'') is a string variable; convert it to a Stata date first"
                exit 109
            }
            local _dfmt : format ``_w''
            if !regexm("`_dfmt'", "^%-?(d|t[cCdwmqh])") {
                quietly count if `touse' & !missing(``_w'') & !inrange(``_w'', 1000, 9999)
                if r(N) {
                    display as error "googlechart: `_w'(``_w'') has no date format and is not a four-digit year; give it one, for example: format ``_w'' %td"
                    exit 198
                }
            }
        }
    }
    if "`type'" == "geo" {
        if "`name'" == "" {
            display as error "googlechart: type(geo) requires name(varname) -- region/country code"
            exit 198
        }
        display as txt "googlechart: type(geo) supports country and US-state level only."
        display as txt "  For county or school-district choropleths, use a mapping command"
        display as txt "  that reads shapefiles."
    }

    * One value variable is drawn (two, x and y, for scatter and bubble).
    local _nuse = cond(inlist("`type'", "scatter", "bubble"), 2, cond(inlist("`type'", "table", "timeline"), 0, 1))
    if `nvar' > `_nuse' {
        display as text "googlechart: note: type(`type') draws `=cond(`_nuse', "only the first `=plural(`_nuse', "variable", "2 variables")'", "no variable")' of `varlist'."
    }

    if `"`macval(title)'"' == "" {
        if      "`type'" == "donut"    local title "Donut chart"
        else if "`type'" == "divbar"   local title "Diverging stacked bar"
        else if "`type'" == "timeline" local title "Timeline"
        else {
            local _tprop = proper("`type'")
            local title  "`_tprop' chart"
        }
    }
    if `"`macval(export)'"' == "" local export "`c(pwd)'/googlechart_`type'.html"
    * If export() starts with "~", expand it here so the HTML writer and the
    * copy step get the same full path; how "~" is handled otherwise differs
    * across operating systems and Stata versions.
    _gc_expandtilde, local(export) path(`"`macval(export)'"')

    * --- Discover the engine and helpers --------------------------
    * The engine is shipped as googlechart_engine.sthlp because Stata's
    * net install only copies files with a small set of recognised
    * extensions (.ado, .sthlp, .mata, .mlib, .dta, ...).  .js is NOT in
    * that list -- net install silently skips it -- so we use .sthlp as
    * a safe container for the JavaScript text.  The contents are not
    * Stata syntax; the file is treated as opaque text and embedded
    * into the output HTML via googlechart_embedjs.
    capture findfile googlechart_engine.sthlp
    if _rc {
        display as error "googlechart: googlechart_engine.sthlp not on adopath."
        display as error "  Make sure the googlechart package is in your _codeshare or local clone."
        exit 601
    }
    local engpath "`r(fn)'"
    _gc_checkexport, export(`"`macval(export)'"') engine(`"`engpath'"')

    * --- Build the long-form row JSON ------------------------------------
    * Schema: each row is one observation with optional fields --
    * name, value, g (series), lev (level), t (time), x, y, start, end,
    * size, t__VAR.  Empty values omitted to keep the JSON tight.
    *
    * Every value is turned into JSON text by the Mata helpers at the end of
    * this file: _gc_jnum() writes numbers at full precision with a "."
    * decimal point whatever -set dp- says, and _gc_jtext()/_gc_jtip() read
    * strings straight from the data (no macro expansion) and escape them.
    * The results are written with `macval()' inside compound quotes.
    tempfile rowjson
    tempname rfh
    quietly file open `rfh' using "`rowjson'", write text replace

    * 1 when the variable is stored as float (written at float precision).
    foreach _w in _v1 _v2 sizevar time {
        local _fl`_w' 0
        if "``_w''" != "" {
            local _st : type ``_w''
            local _fl`_w' = ("`_st'" == "float")
        }
    }
    local _f1 `_fl_v1'
    local _f2 `_fl_v2'
    local _fs `_flsizevar'
    local _ft `_fltime'

    local _first 1
    local _rows_written = 0
    quietly {
        forvalues _i = 1/`=_N' {
            if !`touse'[`_i'] continue

            * --- Build the per-row record -----------------------------
            * For bubble: _v1=x, _v2=y.  For scatter: _v1=x, _v2=y.
            * For timeline: no varlist; uses start/end.
            * For everything else: _v1=value, _v2 unused.
            * The engine knows which fields to consume per type.
            local _x1miss 1
            local _x2miss 1
            if `nvar' >= 1 local _x1miss = missing(`_v1'[`_i'])
            if `nvar' >= 2 local _x2miss = missing(`_v2'[`_i'])

            * Skip rows where the primary numeric is missing.  Two
            * exceptions: divbar treats missing share as 0; timeline
            * relies on start/end (no primary numeric).
            if "`type'" != "timeline" & "`type'" != "table" & `_x1miss' {
                if "`type'" != "divbar" continue
            }
            if inlist("`type'","scatter","bubble") & `_x2miss' continue

            * Resolve string-or-label fields (already JSON-escaped)
            local _nm ""
            local _ov ""
            local _lv ""
            if "`name'"  != "" mata: st_local("_nm", _gc_jtext(`_i', "`name'"))
            if "`over'"  != "" mata: st_local("_ov", _gc_jtext(`_i', "`over'"))
            if "`level'" != "" mata: st_local("_lv", _gc_jtext(`_i', "`level'"))

            * Date / number helper fields
            local _start ""
            local _end   ""
            if "`startvar'" != "" {
                if missing(`startvar'[`_i']) continue
                mata: st_local("_start", _gc_jdate(`_i', "`startvar'"))
            }
            if "`endvar'" != "" {
                if missing(`endvar'[`_i']) continue
                mata: st_local("_end", _gc_jdate(`_i', "`endvar'"))
            }

            if `_chk_center' {
                if `"`macval(_lv)'"' == `"`macval(_jcl)'"' local _clhit 1
            }

            * Emit the row
            if `_first' local _first 0
            else file write `rfh' "," _n
            file write `rfh' "        {"

            * Map varlist to fields per type.  _gc_jnum() returns `null'
            * for a missing value: Stata's own "." is not valid JSON, and
            * the type=table case has no varlist at all.
            if inlist("`type'","scatter","bubble") {
                mata: st_local("_s", _gc_jnum(st_data(`_i', "`_v1'"), `_f1'))
                file write `rfh' `""x":`_s'"'
                mata: st_local("_s", _gc_jnum(st_data(`_i', "`_v2'"), `_f2'))
                file write `rfh' `","y":`_s'"'
                if "`type'" == "bubble" {
                    if "`sizevar'" != "" mata: st_local("_s", _gc_jnum(st_data(`_i', "`sizevar'"), `_fs'))
                    else                 local _s "null"
                    file write `rfh' `","size":`_s'"'
                }
            }
            else if "`type'" == "table" {
                * type(table) typically passes no varlist -- columns come
                * from tooltipvars() instead.  Emit an opening placeholder
                * so the row JSON is valid even when no fields follow.
                file write `rfh' `""_":null"'
            }
            else {
                * For column/bar/line/area/pie/donut/geo/divbar/histogram/combo:
                * primary numeric is the value, optionally with a series.
                if `nvar' >= 1 mata: st_local("_s", _gc_jnum(st_data(`_i', "`_v1'"), `_f1'))
                else           local _s "null"
                file write `rfh' `""value":`_s'"'
            }

            * Block form on purpose: the one-line "if exp command" form
            * expands macros in the command a second time.
            if `"`macval(_nm)'"' != "" {
                file write `rfh' `","name":""' `"`macval(_nm)'"' `"""'
            }
            if `"`macval(_ov)'"' != "" {
                file write `rfh' `","g":""' `"`macval(_ov)'"' `"""'
            }
            if `"`macval(_lv)'"' != "" {
                file write `rfh' `","lev":""' `"`macval(_lv)'"' `"""'
            }
            if `"`_start'"' != ""      file write `rfh' `","start":"`_start'""'
            if `"`_end'"'   != ""      file write `rfh' `","end":"`_end'""'

            * Time dimension (numeric) -- used by bubble/play and reserved
            * for future per-type uses.
            if "`time'" != "" {
                if !missing(`time'[`_i']) {
                    mata: st_local("_s", _gc_jnum(st_data(`_i', "`time'"), `_ft'))
                    file write `rfh' `","t":`_s'"'
                }
            }

            * Tooltipvars (extra columns shown in the data table)
            if "`tooltipvars'" != "" {
            foreach _tv of varlist `tooltipvars' {
                mata: st_local("_s", _gc_jtip(`_i', "`_tv'", 1))
                file write `rfh' `","t__`_tv'":"' `"`macval(_s)'"'
            }
            }

            * filters() values (f__VAR): what the page filters rows on.  A
            * string or value-labeled variable is written as text (the
            * label), any other numeric as a number; missing as null.
            if "`filters'" != "" {
            foreach _fv of local filters {
                mata: st_local("_s", _gc_jtip(`_i', "`_fv'", 0))
                file write `rfh' `","f__`_fv'":"' `"`macval(_s)'"'
            }
            }

            file write `rfh' "}" _n
            local ++_rows_written
        }
    }
    file close `rfh'

    if `_rows_written' == 0 {
        display as error "googlechart: no rows to plot (check [if] / [in] / missing values)"
        exit 459
    }

    if `_chk_center' & !`_clhit' {
        display as error `"googlechart: centerlevel(`macval(centerlevel)') does not match any value of `level' in the rows plotted"'
        exit 198
    }

    * --- Build filter spec JSON ------------------------------------------
    tempfile filterjson
    quietly file open `rfh' using "`filterjson'", write text replace
    file write `rfh' "["
    local _fcount = 0
    if "`filters'" != "" {
    foreach _fv of varlist `filters' {
        if `_fcount' > 0 file write `rfh' ","
        local ++_fcount
        mata: st_local("_lbl", _gc_jstr(st_varlabel("`_fv'")))
        if `"`macval(_lbl)'"' == "" local _lbl "`_fv'"
        capture confirm numeric variable `_fv'
        local _isnum = (_rc == 0)
        local _vlab : value label `_fv'
        * Treat numeric with a value label as categorical, not numeric range
        local _numeric_filter = cond(`_isnum' & "`_vlab'" == "", 1, 0)
        file write `rfh' `"{"var":"`_fv'","label":""' `"`macval(_lbl)'"' `"","numeric":`_numeric_filter'"'
        * Dropdown order for a categorical filter: sorted values (strings),
        * or the labels in order of the underlying codes (value-labeled).
        if !`_numeric_filter' {
            mata: st_local("_lv", _gc_jlevels("`_fv'", "`touse'"))
            file write `rfh' `","levels":"' `"`macval(_lv)'"'
        }
        file write `rfh' "}"
    }
    }

    * The chart places one value per category (and per over() series or divbar
    * level).  When several rows share a cell the last one is drawn, so say so.
    if inlist("`type'","column","bar","line","area","combo","divbar") {
        local _cell2 "`over'"
        if "`type'" == "divbar" local _cell2 "`level'"
        else quietly replace `touse' = 0 if missing(`_v1')
        mata: st_local("_gcdup", strofreal(_gc_hasdup("`name' `_cell2'", "`touse'")))
        if `_gcdup' & "`name'" == "" {
            display as text "googlechart: note: name() is not given, so the rows share one category" ///
                " and the chart shows the last row" cond("`over'" != "", " in each `over' series", "") "."
        }
        else if `_gcdup' & "`filters'" == "" {
            display as text "googlechart: note: some `name'" cond("`_cell2'" != "", " x `_cell2'", "") ///
                " cells have more than one row; the chart shows the last row in each cell."
        }
        else if `_gcdup' {
            display as text "googlechart: note: some `name'" cond("`_cell2'" != "", " x `_cell2'", "") ///
                " cells have more than one row; until filters() narrow them to one row," ///
                " the chart shows the last row in each cell."
        }
    }
    file write `rfh' "]"
    file close `rfh'

    * A level that levelorder() leaves out is not drawn: say which.
    if "`type'" == "divbar" & `"`macval(levelorder)'"' != "" {
        mata: st_local("_lost", _gc_lostlevels("`level'", "`touse'", st_local("levelorder")))
        if `"`macval(_lost)'"' != "" {
            display as text `"googlechart: note: not in levelorder(), so not drawn: `macval(_lost)'"'
        }
    }

    * --- Build placeholder meta JSON (engine still needs the meta block) -
    tempfile metajson
    quietly file open `rfh' using "`metajson'", write text replace
    file write `rfh' "{}"
    file close `rfh'

    * --- Emit final HTML -------------------------------------------------
    local _v1_name "`_v1'"
    if "`_v1_name'" == "" local _v1_name "value"
    local _v2_name "`_v2'"

    googlechart_writehtml,                                                  ///
        engpath("`engpath'") rowjson("`rowjson'") metajson("`metajson'")    ///
        filterjson("`filterjson'") export(`"`macval(export)'"')                     ///
        type("`_engine_type'") scheme("`scheme'")                           ///
        title(`"`macval(title)'"') subtitle(`"`macval(subtitle)'"')         ///
        note(`"`macval(note)'"')                                            ///
        xlabel(`"`macval(xlabel)'"') ylabel(`"`macval(ylabel)'"')           ///
        xvar("`_v1_name'") yvar("`_v2_name'") name("`name'") over("`over'") ///
        level("`level'") time("`time'")                                     ///
        namelabel(`"`macval(namelabel)'"') valuelabel(`"`macval(valuelabel)'"') ///
        levelorder(`"`macval(levelorder)'"') centerlevel(`"`macval(centerlevel)'"') ///
        labelwrap(`"`macval(labelwrap)'"')                                  ///
        isdownload(`is_download') isdatatable(`is_datatable')               ///
        isanimate(`is_animate') istx2036style(`is_tx2036st')                ///
        downloadpos("`downloadpos'")                                        ///
        isstacked(`is_stacked') isnormalize(`is_normalize')                 ///
        isdirectlabels(`is_directlbl') issplitcenter(`is_splitc')          ///
        innerradius(`innerradius') bucketsize(`bucketsize')                 ///
        georegion(`"`macval(georegion)'"') georesolution(`"`macval(georesolution)'"') ///
        combotypes(`"`macval(combotypes)'"') combodefault(`"`macval(combodflt)'"') ///
        legendpos("`legendpos'")                                            ///
        istblsearch(`is_tblsearch') istblsticky(`is_tblsticky')              ///
        tblfrozencols(`tablefrozencols')                                    ///
        width(`width') height(`height')

    display as text _n "[googlechart]  `type' written:"
    display as text `"  {browse "`macval(export)'":`macval(export)'}"'
    display as text "  Rows: `_rows_written'  Scheme: `scheme'"

    return local export `"`macval(export)'"'
    return local type   "`type'"
    return scalar n_rows = `_rows_written'

end


* Expand a leading "~" (bare "~", "~/" or "~\") to the home directory, without
* relying on the operating system, Stata, or Mata to do it.  "~otheruser/..."
* and a "~" anywhere else are left alone.  Result goes to the caller's local.
program define _gc_expandtilde
    version 17.0
    syntax , LOCAL(name) [ PATH(string) ]
    local p `"`macval(path)'"'
    if `"`macval(p)'"' == "~" | strpos(`"`macval(p)'"', "~/") == 1 | strpos(`"`macval(p)'"', "~\") == 1 {
        if lower("`c(os)'") == "windows" local order "USERPROFILE HOMEDRIVEPATH HOME"
        else                              local order "HOME USERPROFILE HOMEDRIVEPATH"
        local home ""
        foreach src of local order {
            if `"`home'"' != "" continue
            if "`src'" == "HOMEDRIVEPATH" {
                local drive : env HOMEDRIVE
                local hpath : env HOMEPATH
                if `"`drive'`hpath'"' != "" local home `"`drive'`hpath'"'
            }
            else local home : env `src'
        }
        if `"`home'"' != "" {
            local rest = substr(`"`macval(p)'"', 2, .)
            if `"`macval(rest)'"' != "" {
                local cl = substr(`"`home'"', -1, 1)
                if `"`cl'"' == "/" | `"`cl'"' == "\" {
                    if length(`"`home'"') > 1 local home = substr(`"`home'"', 1, length(`"`home'"') - 1)
                    else local rest = substr(`"`macval(rest)'"', 2, .)
                }
            }
            local p `"`home'`macval(rest)'"'
        }
    }
    c_local `local' `"`macval(p)'"'
end


* Stop when export() names the dataset in memory, the engine file, or a Stata
* file.  Relative paths, "..", and the case of letters do not matter.
program define _gc_checkexport
    version 17.0
    syntax , EXPort(string) ENGine(string)
    mata: st_local("bad", _gc_badexport(st_local("export"), st_local("engine")))
    if "`bad'" == "" exit
    if "`bad'" == "data" {
        display as error `"googlechart: export(`macval(export)') is the dataset in memory; give the page another name"'
        exit 602
    }
    if "`bad'" == "engine" {
        display as error `"googlechart: export(`macval(export)') is a file of the googlechart package; give the page another name"'
        exit 602
    }
    display as error `"googlechart: export() names a web page; `macval(export)' ends in `bad'"'
    exit 198
end


* ---------------------------------------------------------------------------
* JSON helpers.  Private to this file (Stata compiles them when the file
* loads; only this file can call them).  Do not add a "mata drop" for them.
* Backslash, quote and other awkward characters are built with char() so the
* source holds no escape sequences.
* ---------------------------------------------------------------------------
mata:
// A path in one spelling, lowercase: the folder is the one the system opens,
// so a link to a folder and the folder give one name.
string scalar _gc_normpath(string scalar p0)
{
    string scalar s, dir, base, here

    s = p0
    if (s == "~" | substr(s, 1, 2) == "~/" | substr(s, 1, 2) == "~" + char(92)) {
        stata("local _gc_h : environment " + (st_global("c(os)") == "Windows" ? "USERPROFILE" : "HOME"), 1)
        s = st_local("_gc_h") + substr(s, 2, .)
    }
    s = pathisabs(s) ? s : pathjoin(pwd(), s)
    dir = base = ""
    pathsplit(s, dir, base)
    here = pwd()
    if (_chdir(dir + "/") == 0) {
        s = pathjoin(pwd(), base)
        (void) _chdir(here)
    }
    else s = pathresolve(pwd(), s)
    return(ustrlower(ustrnormalize(subinstr(s, char(92), "/"), "nfc")))
}

// "data", "engine", or the file type when a page may not be written to p.
string scalar _gc_badexport(string scalar p, string scalar engine)
{
    string scalar e, x

    e = _gc_normpath(p)
    if (st_global("c(filename)") != "") {
        if (e == _gc_normpath(st_global("c(filename)"))) return("data")
    }
    if (e == _gc_normpath(engine)) return("engine")
    x = pathsuffix(e)
    return(x == ".dta" | x == ".do" | x == ".ado" ? x : "")
}

// A number as JSON/JavaScript text, or "null" when missing.  Floats are
// written with the fewest digits, from 6 to 9, that give back the same
// float, so 14.2 stays 14.2 rather than 14.19999980926514.  Other types are written so the value reads back
// exactly.  strofreal() always uses "." whatever -set dp- says.
string scalar _gc_jnum(real scalar x, real scalar isfloat)
{
    real scalar y, e, d
    string scalar s

    if (missing(x)) return("null")
    y = x
    if (isfloat) {
        // Mata has no float(): keep a shorter value only when it is less
        // than half a float step from x, so it reads back as the same float.
        if (x != 0) {
            e = floor(log(abs(x))/log(2))
            if (2^e > abs(x))      e = e - 1
            if (2^(e+1) <= abs(x)) e = e + 1
            for (d = 5; d <= 8; d++) {
                y = strtoreal(strofreal(x, "%" + strofreal(d + 8) + "." + strofreal(d) + "e"))
                // below a power of two the floats are twice as close together
                if (abs(y - x) < 2^(e - 24 - (abs(x) < 2^e*(1 + 1e-9) & abs(y) < abs(x)))) break
            }
        }
    }
    if (y == floor(y) & abs(y) <= 9007199254740992) s = strofreal(y, "%21.0f")
    else {
        s = strofreal(y, "%17.0g")
        if (strtoreal(s) != y) s = strofreal(y, "%21.0g")
        if (strtoreal(s) != y) s = strofreal(y, "%24.16e")
    }
    s = strtrim(s)
    if (substr(s, 1, 1) == ".")       s = "0" + s
    else if (substr(s, 1, 2) == "-.") s = "-0" + substr(s, 2, .)
    return(s)
}

// Escape a string for use inside a double-quoted JSON string that sits in an
// inline <script> block and is written by -file write- in compound quotes.
string scalar _gc_jstr(string scalar s)
{
    real scalar i
    string scalar bs, q

    bs = char(92)
    q  = char(34)
    s = subinstr(s, bs, bs + bs)
    s = subinstr(s, q, bs + q)
    s = subinstr(s, char(10), bs + "n")
    s = subinstr(s, char(13), bs + "r")
    s = subinstr(s, char(9),  bs + "t")
    s = subinstr(s, char(8),  bs + "b")
    s = subinstr(s, char(12), bs + "f")
    for (i = 1; i <= 31; i++) {
        if (i != 8 & i != 9 & i != 10 & i != 12 & i != 13) {
            s = subinstr(s, char(i), bs + "u00" + (i < 16 ? "0" : "1") + substr("0123456789abcdef", mod(i, 16) + 1, 1))
        }
    }
    // "</" would end the <script> block early.
    s = subinstr(s, "<" + "/", "<" + bs + "/")
    // Keep -file write-'s compound quotes intact: a quote followed by an
    // apostrophe would close them early, and a backtick right before the
    // closing quote would open a nested pair.
    s = subinstr(s, q + char(39), q + bs + "u0027")
    if (substr(s, 1, 1) == char(39))  s = bs + "u0027" + substr(s, 2, .)
    if (substr(s, -1, 1) == char(96)) s = substr(s, 1, strlen(s) - 1) + bs + "u0060"
    return(s)
}

// 1 when v has a date format that _gc_jdate() turns into a calendar date.
real scalar _gc_isdate(string scalar v)
{
    string scalar f

    f = subinstr(st_varformat(v), "-", "")
    return(substr(f, 1, 2) == "%d" | (substr(f, 1, 2) == "%t" & strpos("cCdwmqh", substr(f, 3, 1)) > 0))
}

// The values of level variable v that the pipe-separated list does not name.
string scalar _gc_lostlevels(string scalar v, string scalar tu, string scalar list)
{
    real colvector obs
    string colvector t
    real scalar i
    string scalar out

    obs = selectindex(st_data(., tu))
    t = J(rows(obs), 1, "")
    for (i = 1; i <= rows(obs); i++) t[i] = _gc_jtext(obs[i], v)
    t = uniqrows(t)
    out = ""
    list = "|" + _gc_jstr(list) + "|"
    for (i = 1; i <= rows(t); i++) {
        if (strpos(list, "|" + t[i] + "|") == 0 | t[i] == "") {
            out = out + (out == "" ? "" : ", ") + (t[i] == "" ? "(missing)" : t[i])
        }
    }
    return(out)
}

// The text of observation i of variable v, JSON-escaped: the string itself,
// the value label of a labeled numeric, a date as YYYY-MM-DD, or the number;
// "" when missing.
string scalar _gc_jtext(real scalar i, string scalar v)
{
    real scalar x
    string scalar lab, t

    if (st_isstrvar(v)) return(_gc_jstr(st_sdata(i, v)))
    x = st_data(i, v)
    if (missing(x)) return("")
    lab = st_varvaluelabel(v)
    if (lab != "") {
        if (st_vlexists(lab)) {
            t = st_vlmap(lab, x)
            if (t != "") return(_gc_jstr(t))
        }
    }
    if (_gc_isdate(v)) return(_gc_jdate(i, v))
    return(_gc_jnum(x, st_vartype(v) == "float"))
}

// A tooltip/table cell as a complete JSON token: a quoted string for string
// and value-labeled variables (and for dates when dates = 1), a number
// otherwise, null when missing.
string scalar _gc_jtip(real scalar i, string scalar v, real scalar dates)
{
    string scalar q

    q = char(34)
    if (st_isstrvar(v)) return(q + _gc_jstr(st_sdata(i, v)) + q)
    if (missing(st_data(i, v))) return("null")
    if (st_varvaluelabel(v) != "" | (dates & _gc_isdate(v))) return(q + _gc_jtext(i, v) + q)
    return(_gc_jnum(st_data(i, v), st_vartype(v) == "float"))
}

// The distinct non-missing values of v among observations where tu != 0,
// as a JSON array of strings: sorted strings for a string variable; for a
// numeric one, codes in ascending order written as _gc_jtext() writes them
// (the value label when there is one).
string scalar _gc_jlevels(string scalar v, string scalar tu)
{
    real colvector x
    string colvector sx
    string scalar out, q, lab, t
    real scalar i, isfl

    q = char(34)
    out = ""
    if (st_isstrvar(v)) {
        sx = uniqrows(st_sdata(., v, tu))
        for (i = 1; i <= rows(sx); i++) {
            if (sx[i] == "") continue
            out = out + (out == "" ? "" : ",") + q + _gc_jstr(sx[i]) + q
        }
    }
    else {
        x = uniqrows(st_data(., v, tu))
        lab = st_varvaluelabel(v)
        isfl = (st_vartype(v) == "float")
        for (i = 1; i <= rows(x); i++) {
            if (missing(x[i])) continue
            t = ""
            if (lab != "") {
                if (st_vlexists(lab)) t = st_vlmap(lab, x[i])
            }
            if (t != "") t = _gc_jstr(t)
            else         t = _gc_jnum(x[i], isfl)
            out = out + (out == "" ? "" : ",") + q + t + q
        }
    }
    return("[" + out + "]")
}

// 1 when two observations with tu != 0 share the same values of vars.
// Does not change the sort order of the data.
real scalar _gc_hasdup(string scalar vars, string scalar tu)
{
    string rowvector vv
    string colvector key
    real colvector obs
    real scalar i, j

    // compare the text the page shows: .a and .b are both blank, and two
    // codes can have the same label
    vv  = tokens(vars)
    obs = selectindex(st_data(., tu))
    key = J(rows(obs), 1, "")
    for (j = 1; j <= cols(vv); j++) {
        for (i = 1; i <= rows(obs); i++) key[i] = key[i] + char(31) + _gc_jtext(obs[i], vv[j])
    }
    return(rows(uniqrows(key)) < rows(key))
}

// A timeline start/end value.  A %tc / %tC datetime becomes an ISO date-time
// (YYYY-MM-DDTHH:MM:SS, with .sss when there are milliseconds); a %td date
// an ISO date (YYYY-MM-DD); a %tw / %tm / %tq / %th date the ISO date its
// period starts on; a %ty year, or a variable without a date format, the
// number (the page reads a four-digit number as 1 January of that year).
string scalar _gc_jdate(real scalar i, string scalar v)
{
    real scalar x
    string scalar f, k

    x = st_data(i, v)
    f = subinstr(st_varformat(v), "-", "")
    if (substr(f, 1, 2) == "%d") k = "d"
    else if (substr(f, 1, 2) == "%t") k = substr(f, 3, 1)
    else k = ""
    if (k == "c" | k == "C") {
        if (k == "C") x = cofC(x)
        if (mod(x, 1000) != 0) return(strofreal(x, "%tcCCYY-NN-DD!THH:MM:SS.sss"))
        return(strofreal(x, "%tcCCYY-NN-DD!THH:MM:SS"))
    }
    if (k == "d") return(strofreal(x, "%tdCCYY-NN-DD"))
    if (k == "w") return(strofreal(dofw(x), "%tdCCYY-NN-DD"))
    if (k == "m") return(strofreal(dofm(x), "%tdCCYY-NN-DD"))
    if (k == "q") return(strofreal(dofq(x), "%tdCCYY-NN-DD"))
    if (k == "h") return(strofreal(dofh(x), "%tdCCYY-NN-DD"))
    return(_gc_jnum(x, st_vartype(v) == "float"))
}
end
