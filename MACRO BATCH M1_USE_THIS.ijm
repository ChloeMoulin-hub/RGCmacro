
// Analyze a single image
function img_analyzer(dir, filename) {
    if (!endsWith(filename, "tif")) return;

open(dir + filename);  
title = getTitle();

rename("Image");

// Preprocessing
run("8-bit");
run("Despeckle");
run("Gaussian Blur...", "sigma=5");

// Background subtraction
run("Duplicate...", " ");
run("Gaussian Blur...", "sigma=25");
imageCalculator("Subtract", "Image", "Image-1");
// Cleanup
selectWindow("Image-1");
close();

// Feature enhancement
run("Mexican Hat Filter", "radius=3");
run("Morphological Filters", "operation=Closing element=Disk radius=25");

// Cleanup
selectWindow("Image");
close();

// Thresholding and particle analysis
selectWindow("Image-Closing");
run("Auto Threshold", "method=Li ignore_black ignore_white white");
run("Analyze Particles...", "size=150-Infinity pixel circularity=0.00-0.20 show=Masks exclude");

// Skeleton analysis
selectWindow("Image-Closing");
close();
run("Invert LUT");
run("Skeletonize (2D/3D)");
run("Analyze Skeleton (2D/3D)", "prune=none calculate show display");

// Save outputs
selectWindow("Longest shortest paths");
saveAs("Tiff", out + title + "_Longest shortest paths");

selectWindow("Tagged skeleton");
saveAs("Tiff", out + title + "_Tagged skeleton");

selectWindow("Mask of Image-Closing");
saveAs("Tiff", out + title + "_Mask of Image-Closing");

selectWindow("Mask-labeled-skeletons");
saveAs("Tiff", out + title + "_Mask-labeled-skeletons");

// Close all images
while (nImages > 0) {
    close();
}

// Save results
selectWindow("Results");
saveAs("Text", out + title + "_Results.csv");
run("Close");

selectWindow("Branch information");
saveAs("Text", out + title + "_Branch information.csv");
run("Close");


}


    
// List and process files
function listFiles(dir) {
    list = getFileList(dir);
    for (i = 0; i < list.length; i++) {
        if (endsWith(list[i], "/")) {
            listFiles(dir + list[i]);
        } else {
            img_analyzer(dir, list[i]);
        }
    }
}


// Main execution
setOption("BlackBackground", true);
setBatchMode(true);
print("\\Clear");

dir = getDirectory("Choose a Directory ");
out=getDirectory("Thresholded_images");
listFiles(dir);

print("\\Clear");
print("END");
