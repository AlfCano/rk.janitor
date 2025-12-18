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
  
    var df = getValue("dup_df");
    var mode = getValue("dup_mode");
    var vars = getValue("dup_vars");

    var cols = [];

    if (vars) {
        var varList = vars.split("\n");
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
  
    echo("require(janitor)\n");
    echo("require(dplyr)\n");
    if (cmd != "") {
        echo("preview_data <- " + cmd + "\n");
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
  
    var df = getValue("dup_df");
    var mode = getValue("dup_mode");
    var vars = getValue("dup_vars");

    var cols = [];

    if (vars) {
        var varList = vars.split("\n");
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
  
    if(cmd != "") {
        echo("dupe_result <- " + cmd + "\n");
    }
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Manage Duplicates results")).print();	
	}
    if (typeof is_preview === "undefined" || !is_preview) {
        var mode = getValue("dup_mode");
        var save_name = getValue("dup_save_obj.objectname");
        var verb = (mode == "find") ? "Found" : "Removed";
        echo("rk.header(\"Duplicates " + verb + " (saved as " + save_name + ")\", level=3);\n");
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var dupSaveObj = getValue("dup_save_obj");
		var dupSaveObjActive = getValue("dup_save_obj.active");
		var dupSaveObjParent = getValue("dup_save_obj.parent");
		// assign object to chosen environment
		if(dupSaveObjActive) {
			echo(".GlobalEnv$" + dupSaveObj + " <- dupe_result\n");
		}	
	}

}

