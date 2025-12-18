// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};

        var df = '';
        var raw_col = '';

        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            df = parts[0];
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/["']/g, '');
        } else if (fullPath.indexOf('$') > -1) {
            var parts = fullPath.split('$');
            df = parts[0];
            raw_col = parts[1];
        } else {
            raw_col = fullPath;
        }
        return { df: df, raw_col: raw_col };
    }
  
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
            cmd += " %>% janitor::adorn_totals(where = c(\"row\", \"col\"))";
        }

        if (show_pct == "1") {
            cmd += " %>% janitor::adorn_percentages(\"all\")";
        }

        if (fmt_pct == "1") {
            cmd += " %>% janitor::adorn_pct_formatting(digits = 1)";
        }

        if (show_ns == "1") {
            cmd += " %>% janitor::adorn_ns()";
        }
    }
  
    echo("require(janitor)\n");
    echo("require(dplyr)\n");
    if (cmd != "") {
        echo("temp_result <- " + cmd + "\n");
        echo("if(is.list(temp_result) && !is.data.frame(temp_result)) {\n");
        echo("  preview_data <- dplyr::bind_rows(temp_result, .id = \"Split_Group\")\n");
        echo("} else {\n");
        echo("  preview_data <- temp_result\n");
        echo("}\n");
    }
  
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(janitor)){stop(" + i18n("Preview not available, because package janitor is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(janitor)\n");
	}	if(is_preview) {
		echo("if(!base::require(dplyr)){stop(" + i18n("Preview not available, because package dplyr is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(dplyr)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};

        var df = '';
        var raw_col = '';

        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            df = parts[0];
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/["']/g, '');
        } else if (fullPath.indexOf('$') > -1) {
            var parts = fullPath.split('$');
            df = parts[0];
            raw_col = parts[1];
        } else {
            raw_col = fullPath;
        }
        return { df: df, raw_col: raw_col };
    }
  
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
            cmd += " %>% janitor::adorn_totals(where = c(\"row\", \"col\"))";
        }

        if (show_pct == "1") {
            cmd += " %>% janitor::adorn_percentages(\"all\")";
        }

        if (fmt_pct == "1") {
            cmd += " %>% janitor::adorn_pct_formatting(digits = 1)";
        }

        if (show_ns == "1") {
            cmd += " %>% janitor::adorn_ns()";
        }
    }
  
    if (cmd != "") {
        echo("my_tabyl <- " + cmd + "\n");
        echo("print(my_tabyl)\n");
    }
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Frequency Tables results")).print();	
	}
    if (typeof is_preview === "undefined" || !is_preview) {
        echo("rk.header(\"Frequency Table (tabyl)\", level=3);\n");
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var tabSaveObj = getValue("tab_save_obj");
		var tabSaveObjActive = getValue("tab_save_obj.active");
		var tabSaveObjParent = getValue("tab_save_obj.parent");
		// assign object to chosen environment
		if(tabSaveObjActive) {
			echo(".GlobalEnv$" + tabSaveObj + " <- my_tabyl\n");
		}	
	}

}

