// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    var df = getValue("san_df");
    var do_rows = getValue("san_rem_rows");
    var do_cols = getValue("san_rem_cols");
    var do_const = getValue("san_rem_const");
    var const_na = getValue("san_const_na");

    var cmd = "";

    if (df) {
        cmd = df;

        var which_args = [];
        if (do_rows == "1") which_args.push("\"rows\"");
        if (do_cols == "1") which_args.push("\"cols\"");

        if (which_args.length > 0) {
            cmd += " %>% janitor::remove_empty(which = c(" + which_args.join(", ") + "), quiet = TRUE)";
        }

        if (do_const == "1") {
            var na_arg = (const_na == "1") ? "TRUE" : "FALSE";
            cmd += " %>% janitor::remove_constant(na.rm = " + na_arg + ", quiet = TRUE)";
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

    var df = getValue("san_df");
    var do_rows = getValue("san_rem_rows");
    var do_cols = getValue("san_rem_cols");
    var do_const = getValue("san_rem_const");
    var const_na = getValue("san_const_na");

    var cmd = "";

    if (df) {
        cmd = df;

        var which_args = [];
        if (do_rows == "1") which_args.push("\"rows\"");
        if (do_cols == "1") which_args.push("\"cols\"");

        if (which_args.length > 0) {
            cmd += " %>% janitor::remove_empty(which = c(" + which_args.join(", ") + "), quiet = TRUE)";
        }

        if (do_const == "1") {
            var na_arg = (const_na == "1") ? "TRUE" : "FALSE";
            cmd += " %>% janitor::remove_constant(na.rm = " + na_arg + ", quiet = TRUE)";
        }
    }
  
    if (cmd != "") {
        echo("clean_data <- " + cmd + "\n");
    }
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Sanitize Data results")).print();	
	}
    if (typeof is_preview === "undefined" || !is_preview) {
        var save_name = getValue("san_save_obj.objectname");
        echo("rk.header(\"Data Sanitized: " + save_name + "\", level=3);\n");
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var sanSaveObj = getValue("san_save_obj");
		var sanSaveObjActive = getValue("san_save_obj.active");
		var sanSaveObjParent = getValue("san_save_obj.parent");
		// assign object to chosen environment
		if(sanSaveObjActive) {
			echo(".GlobalEnv$" + sanSaveObj + " <- clean_data\n");
		}	
	}

}

