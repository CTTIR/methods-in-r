# How many units enter the comparison?

[Read Methods in R](https://cttir.github.io/methods-in-r/) · [R script](analysis.R) · [Results](results.csv)

Twenty observations in the sleep experiment give ten paired differences. In ToothGrowth each animal supplies one response. ChickWeight has a third structure. The same bird returns on successive days, and some birds leave the series early. Start the sample size calculation by identifying the unit that can provide a fresh comparison.

![How many units enter the comparison?](comparison.png)

| Study | Rows | Units | Eligible |
| --- | --- | --- | --- |
| Sleep | 20 | 10 | 10 |
| Teeth | 60 | 60 | 20 |
| Weight | 578 | 50 | 45 |

The last column counts complete units for the stated contrast. For sleep we compare treatments within each person. For tooth growth we retain the two supplements at the middle dose and count individual animals across both groups. For weight we compare days 0 and 21 within birds. The bars show just how much the answer changes as we change the denominator. The difference between the last two bars in the third panel also raises a question about follow-up. Restricting the data to complete pairs may select birds that differ at baseline.

## Repeat the calculation

Open the public-data directory of a [local copy](https://github.com/CTTIR/methods-in-r/archive/refs/heads/main.zip) of this book in R. The script writes the figure and the unrounded results in the working directory. Keep a copy of the session information when comparing versions.

```r
source("analysis.R")
sessionInfo()
```

## Data and methods

- [sleep](https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/sleep.html) · Cushny and Peebles (1905), Student (1908).
- [ToothGrowth](https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/ToothGrowth.html) · Bliss (1952), The Statistics of Bioassay.
- [ChickWeight](https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/ChickWeight.html) · Crowder and Hand (1990), Analysis of Repeated Measures.
- [R Core Team](https://www.R-project.org/). R 4.6.2. See also the references in the linked data documentation.
