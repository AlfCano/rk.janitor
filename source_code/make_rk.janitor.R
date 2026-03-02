local({
  # =========================================================================================
  # 1. Package Definition and Metadata
  # =========================================================================================
  require(rkwarddev)
  rkwarddev.required("0.10-3")

  package_about <- rk.XML.about(
    name = "rk.janitor",
    author = person(
      given = "Alfonso",
      family = "Cano",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "An RKWard plugin package for data cleaning and validation using the 'janitor' and 'dplyr' libraries.",
      version = "0.0.2",
      url = "https://github.com/AlfCano/rk.janitor",
      license = "GPL (>= 3)"
    )
  )

  common_hierarchy <- list("data", "Data Cleaning (janitor)")

  # =========================================================================================
  # 2. JS Helper (Variable Parsing)
  # =========================================================================================
  js_parse_helper <- "
    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};

        var df = '';
        var raw_col = '';

        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            df = parts[0];
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/[\"']/g, '');
        } else if (fullPath.indexOf('$') > -1) {
            var parts = fullPath.split('$');
            df = parts[0];
            raw_col = parts[1];
        } else {
            raw_col = fullPath;
        }
        return { df: df, raw_col: raw_col };
    }
  "

  # =========================================================================================
  # COMPONENT 1: Sanitize Data
  # =========================================================================================

  help_sanitize <- rk.rkh.doc(
    title = rk.rkh.title(text = "Sanitize Data"),
    summary = rk.rkh.summary(text = "Automatically remove empty rows, empty columns, or constant columns (zero variance) from a dataframe."),
    usage = rk.rkh.usage(text = "Select the dataframe and check the cleaning operations you wish to perform.")
  )

  san_selector <- rk.XML.varselector(id.name = "san_selector")
  san_df <- rk.XML.varslot(label = "Dataframe to clean", source = "san_selector", classes = "data.frame", required = TRUE, id.name = "san_df")

  san_opts <- rk.XML.frame(
      rk.XML.cbox(label = "Remove empty rows (remove_empty)", value = "1", id.name = "san_rem_rows"),
      rk.XML.cbox(label = "Remove empty columns (remove_empty)", value = "1", id.name = "san_rem_cols"),
      rk.XML.cbox(label = "Remove constant columns (remove_constant)", value = "1", id.name = "san_rem_const"),
      rk.XML.cbox(label = "Ignore NA in constant check (na.rm=TRUE)", value = "1", id.name = "san_const_na"),
      label = "Cleaning Options"
  )

  san_save <- rk.XML.saveobj(label = "Save cleaned data as", chk = TRUE, initial = "clean_data", id.name = "san_save_obj")
  san_preview <- rk.XML.preview(mode = "data")

  dialog_sanitize <- rk.XML.dialog(
    label = "Sanitize Data",
    child = rk.XML.row(
        san_selector,
        rk.XML.col(san_df, san_opts, san_save, san_preview)
    )
  )

  js_body_sanitize <- '
    var df = getValue("san_df");
    var do_rows = getValue("san_rem_rows");
    var do_cols = getValue("san_rem_cols");
    var do_const = getValue("san_rem_const");
    var const_na = getValue("san_const_na");

    var cmd = "";

    if (df) {
        cmd = df;

        var which_args = [];
        if (do_rows == "1") which_args.push("\\\"rows\\\"");
        if (do_cols == "1") which_args.push("\\\"cols\\\"");

        if (which_args.length > 0) {
            cmd += " %>% janitor::remove_empty(which = c(" + which_args.join(", ") + "), quiet = TRUE)";
        }

        if (do_const == "1") {
            var na_arg = (const_na == "1") ? "TRUE" : "FALSE";
            cmd += " %>% janitor::remove_constant(na.rm = " + na_arg + ", quiet = TRUE)";
        }
    }
  '

  js_calc_sanitize <- paste0(js_body_sanitize, '
    if (cmd != "") {
        echo("clean_data <- " + cmd + "\\n");
    }
  ')

  js_preview_sanitize <- paste0(js_body_sanitize, '
    echo("require(janitor)\\n");
    echo("require(dplyr)\\n");
    if (cmd != "") {
        echo("preview_data <- " + cmd + "\\n");
    }
  ')

  js_print_sanitize <- '
    if (typeof is_preview === "undefined" || !is_preview) {
        var save_name = getValue("san_save_obj.objectname");
        echo("rk.header(\\"Data Sanitized: " + save_name + "\\", level=3);\\n");
    }
  '

  component_sanitize <- rk.plugin.component(
    "Sanitize Data",
    xml = list(dialog = dialog_sanitize),
    js = list(require=c("janitor", "dplyr"), calculate = js_calc_sanitize, preview = js_preview_sanitize, printout = js_print_sanitize),
    hierarchy = common_hierarchy,
    rkh = list(help = help_sanitize)
  )

  # =========================================================================================
  # COMPONENT 2: Manage Duplicates
  # =========================================================================================

  help_dupes <- rk.rkh.doc(
    title = rk.rkh.title(text = "Manage Duplicates"),
    summary = rk.rkh.summary(text = "Find duplicate rows based on specific columns, or remove them to create a unique dataset."),
    usage = rk.rkh.usage(text = "Select a dataframe and optional columns. Leave columns empty to check the entire row.")
  )

  dup_selector <- rk.XML.varselector(id.name = "dup_selector")

  # NEW: Explicit Dataframe Slot
  dup_df <- rk.XML.varslot(label = "Dataframe (Required)", source = "dup_selector", classes = "data.frame", required = TRUE, id.name = "dup_df")

  dup_mode <- rk.XML.radio(label = "Action", options = list(
      "Find Duplicates (get_dupes)" = list(val = "find", chk = TRUE),
      "Remove Duplicates (distinct)" = list(val = "remove")
  ), id.name = "dup_mode")

  dup_vars <- rk.XML.varslot(label = "Variables to check (Select none to check all)", source = "dup_selector", multi = TRUE, id.name = "dup_vars")

  dup_save <- rk.XML.saveobj(label = "Save result as", chk = TRUE, initial = "dupe_result", id.name = "dup_save_obj")
  dup_preview <- rk.XML.preview(mode = "data")

  dialog_dupes <- rk.XML.dialog(
    label = "Manage Duplicates",
    child = rk.XML.row(
        dup_selector,
        rk.XML.col(dup_df, dup_mode, dup_vars, dup_save, dup_preview)
    )
  )

  js_body_dupes <- paste0(js_parse_helper, '
    var df = getValue("dup_df");
    var mode = getValue("dup_mode");
    var vars = getValue("dup_vars");

    var cols = [];

    if (vars) {
        var varList = vars.split("\\n");
        for (var i = 0; i < varList.length; i++) {
            var p = parseVar(varList[i]);
            cols.push(p.raw_col);
        }
    }

    var cmd = "";
    if (df) {
        var col_args = cols.join(", ");
        if (col_args) { col_args = ", " + col_args; } // Add leading comma if vars exist

        if (mode == "find") {
            // janitor::get_dupes(df [, vars])
            cmd = "janitor::get_dupes(" + df + col_args + ")";
        } else {
            // dplyr::distinct(df [, vars], .keep_all=TRUE)
            cmd = "dplyr::distinct(" + df + col_args + ", .keep_all = TRUE)";
        }
    }
  ')

  js_calc_dupes <- paste0(js_body_dupes, '
    if(cmd != "") {
        echo("dupe_result <- " + cmd + "\\n");
    }
  ')

  js_preview_dupes <- paste0(js_body_dupes, '
    echo("require(janitor)\\n");
    echo("require(dplyr)\\n");
    if (cmd != "") {
        echo("preview_data <- " + cmd + "\\n");
    }
  ')

  js_print_dupes <- '
    if (typeof is_preview === "undefined" || !is_preview) {
        var mode = getValue("dup_mode");
        var save_name = getValue("dup_save_obj.objectname");
        var verb = (mode == "find") ? "Found" : "Removed";
        echo("rk.header(\\"Duplicates " + verb + " (saved as " + save_name + ")\\", level=3);\\n");
    }
  '

  component_dupes <- rk.plugin.component(
    "Manage Duplicates",
    xml = list(dialog = dialog_dupes),
    js = list(require=c("janitor", "dplyr"), calculate = js_calc_dupes, preview = js_preview_dupes, printout = js_print_dupes),
    hierarchy = common_hierarchy,
    rkh = list(help = help_dupes)
  )

  # =========================================================================================
  # COMPONENT 3: Frequency Tables (tabyl)
  # =========================================================================================

  help_tabyl <- rk.rkh.doc(
    title = rk.rkh.title(text = "Frequency Tables (tabyl)"),
    summary = rk.rkh.summary(text = "Create fully-featured frequency tables and crosstabs with automatic percentage formatting."),
    usage = rk.rkh.usage(text = "Select 1 to 3 variables. Configure adornments (Totals, Percentages) as needed.")
  )

  tab_selector <- rk.XML.varselector(id.name = "tab_selector")

  tab_var1 <- rk.XML.varslot(label = "Row Variable (Required)", source = "tab_selector", required = TRUE, id.name = "tab_var1")
  tab_var2 <- rk.XML.varslot(label = "Column Variable (Optional)", source = "tab_selector", id.name = "tab_var2")
  tab_var3 <- rk.XML.varslot(label = "Split List Variable (Optional)", source = "tab_selector", id.name = "tab_var3")

  tab_opts <- rk.XML.col(
      rk.XML.cbox(label = "Show Totals", value = "1", id.name = "adorn_totals"),
      rk.XML.cbox(label = "Show Percentages", value = "1", id.name = "adorn_percentages"),
      rk.XML.cbox(label = "Format Percentages (e.g., 50.0%)", value = "1", id.name = "adorn_pct_fmt"),
      rk.XML.cbox(label = "Show Counts (in parentheses)", value = "1", id.name = "adorn_ns"),
      rk.XML.cbox(label = "Show Missing Values", value = "1", id.name = "show_na", chk = TRUE)
  )

  tab_save <- rk.XML.saveobj(label = "Save table object as", chk = TRUE, initial = "my_tabyl", id.name = "tab_save_obj")
  tab_preview <- rk.XML.preview(mode = "data")

  dialog_tabyl <- rk.XML.dialog(
    label = "Frequency Tables (tabyl)",
    child = rk.XML.row(
        tab_selector,
        rk.XML.col(tab_var1, tab_var2, tab_var3, rk.XML.frame(tab_opts, label="Adornments"), tab_save, tab_preview)
    )
  )

  js_body_tabyl <- paste0(js_parse_helper, '
    var v1 = getValue("tab_var1");
    var v2 = getValue("tab_var2");
    var v3 = getValue("tab_var3");

    var show_totals = getValue("adorn_totals");
    var show_pct = getValue("adorn_percentages");
    var fmt_pct = getValue("adorn_pct_fmt");
    var show_ns = getValue("adorn_ns");
    var show_na = getValue("show_na");

    var p1 = parseVar(v1);
    var df = p1.df;

    var cmd = "";

    if (df != "") {
        var cols = [p1.raw_col];
        if (v2) cols.push(parseVar(v2).raw_col);
        if (v3) cols.push(parseVar(v3).raw_col);

        var show_na_arg = (show_na == "1") ? "TRUE" : "FALSE";
        cmd = df + " %>% janitor::tabyl(" + cols.join(", ") + ", show_na = " + show_na_arg + ")";

        if (show_totals == "1") {
            cmd += " %>% janitor::adorn_totals(where = c(\\\"row\\\", \\\"col\\\"))";
        }

        if (show_pct == "1") {
            cmd += " %>% janitor::adorn_percentages(\\\"all\\\")";
        }

        if (fmt_pct == "1") {
            cmd += " %>% janitor::adorn_pct_formatting(digits = 1)";
        }

        if (show_ns == "1") {
            cmd += " %>% janitor::adorn_ns()";
        }
    }
  ')

  js_calc_tabyl <- paste0(js_body_tabyl, '
    if (cmd != "") {
        echo("my_tabyl <- " + cmd + "\\n");
        echo("print(my_tabyl)\\n");
    }
  ')

  js_preview_tabyl <- paste0(js_body_tabyl, '
    echo("require(janitor)\\n");
    echo("require(dplyr)\\n");
    if (cmd != "") {
        echo("temp_result <- " + cmd + "\\n");
        echo("if(is.list(temp_result) && !is.data.frame(temp_result)) {\\n");
        echo("  preview_data <- dplyr::bind_rows(temp_result, .id = \\"Split_Group\\")\\n");
        echo("} else {\\n");
        echo("  preview_data <- temp_result\\n");
        echo("}\\n");
    }
  ')

  js_print_tabyl <- '
    if (typeof is_preview === "undefined" || !is_preview) {
        echo("rk.header(\\"Frequency Table (tabyl)\\", level=3);\\n");
    }
  '

  component_tabyl <- rk.plugin.component(
    "Frequency Tables",
    xml = list(dialog = dialog_tabyl),
    js = list(require=c("janitor", "dplyr"), calculate = js_calc_tabyl, preview = js_preview_tabyl, printout = js_print_tabyl),
    hierarchy = common_hierarchy,
    rkh = list(help = help_tabyl)
  )

  # =========================================================================================
  # COMPONENT 4: Inspect Cases
  # =========================================================================================

  help_inspect <- rk.rkh.doc(
    title = rk.rkh.title(text = "Inspect Cases"),
    summary = rk.rkh.summary(text = "Quickly view specific rows of a dataframe (Top, Bottom, or Random)."),
    usage = rk.rkh.usage(text = "Select a dataframe, a method, and the number of cases to view.")
  )

  insp_selector <- rk.XML.varselector(id.name = "insp_selector")
  insp_df <- rk.XML.varslot(label = "Dataframe", source = "insp_selector", classes = "data.frame", required = TRUE, id.name = "insp_df")

  insp_mode <- rk.XML.radio(label = "Method", options = list(
      "Head (First N rows)" = list(val = "head", chk = TRUE),
      "Tail (Last N rows)" = list(val = "tail"),
      "Random Sample (N rows)" = list(val = "sample")
  ), id.name = "insp_mode")

  insp_n <- rk.XML.spinbox(label = "Number of cases (n)", min = 1, max = 1000, initial = 10, id.name = "insp_n")

  insp_preview <- rk.XML.preview(mode = "data")

  dialog_inspect <- rk.XML.dialog(
    label = "Inspect Cases",
    child = rk.XML.row(
        insp_selector,
        rk.XML.col(insp_df, insp_mode, insp_n, insp_preview)
    )
  )

  js_body_inspect <- '
    var df = getValue("insp_df");
    var mode = getValue("insp_mode");
    var n = getValue("insp_n");
    var cmd = "";

    if (df) {
        if (mode == "head") {
            cmd = "head(" + df + ", n = " + n + ")";
        } else if (mode == "tail") {
            cmd = "tail(" + df + ", n = " + n + ")";
        } else {
            cmd = "dplyr::slice_sample(" + df + ", n = " + n + ")";
        }
    }
  '

  js_calc_inspect <- paste0(js_body_inspect, '
    if (cmd != "") {
        echo("print(" + cmd + ")\\n");
    }
  ')

  js_preview_inspect <- paste0(js_body_inspect, '
    echo("require(dplyr)\\n");
    if (cmd != "") {
        echo("preview_data <- " + cmd + "\\n");
    }
  ')

  js_print_inspect <- '
    if (typeof is_preview === "undefined" || !is_preview) {
        echo("rk.header(\\"Case Inspection\\", level=3);\\n");
    }
  '

  component_inspect <- rk.plugin.component(
    "Inspect Cases",
    xml = list(dialog = dialog_inspect),
    js = list(require="dplyr", calculate = js_calc_inspect, preview = js_preview_inspect, printout = js_print_inspect),
    hierarchy = common_hierarchy,
    rkh = list(help = help_inspect)
  )

  # =========================================================================================
  # BUILD SKELETON
  # =========================================================================================

  rk.plugin.skeleton(
    about = package_about,
    path = ".",
    xml = list(dialog = dialog_sanitize),
    js = list(
        require = c("janitor", "dplyr"),
        calculate = js_calc_sanitize,
        printout = js_print_sanitize,
        preview = js_preview_sanitize
    ),
    rkh = list(help = help_sanitize),

    # Sub-components
    components = list(
        component_dupes,
        component_tabyl,
        component_inspect
    ),

    pluginmap = list(
        name = "Sanitize Data",
        hierarchy = common_hierarchy
    ),
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE,
    overwrite = TRUE,
    show = FALSE
  )

  cat("\nPlugin package 'rk.janitor' (v0.0.2) generated successfully.\n")
  cat("  1. rk.updatePluginMessages(path=\".\")\n")
  cat("  2. devtools::install(\".\")\n")
})
