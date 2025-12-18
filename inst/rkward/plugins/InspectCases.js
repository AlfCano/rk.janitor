// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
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
  
    echo("require(dplyr)\n");
    if (cmd != "") {
        echo("preview_data <- " + cmd + "\n");
    }
  
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(dplyr)){stop(" + i18n("Preview not available, because package dplyr is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(dplyr)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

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
  
    if (cmd != "") {
        echo("print(" + cmd + ")\n");
    }
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Inspect Cases results")).print();	
	}
    if (typeof is_preview === "undefined" || !is_preview) {
        echo("rk.header(\"Case Inspection\", level=3);\n");
    }
  

}

