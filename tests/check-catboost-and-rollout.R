# Run from the project root with catboost and swCRTdesign installed.
# The displayed R examples remain static in the HTML, EPUB and PDF builds.
example <- function(file) {
  lines <- readLines(file, warn = FALSE)
  start <- which(lines == paste0(strrep(intToUtf8(96), 3), "r"))
  end <- which(lines == strrep(intToUtf8(96), 3))
  stopifnot(length(start) == 1L, length(end) == 1L, end > start + 1L)
  env <- new.env()
  eval(parse(text = lines[(start + 1L):(end - 1L)]), envir = env)
  list(scope = env, prose = paste(lines[-(start:end)], collapse = " "))
}

for (name in c("catboost", "swCRTdesign")) {
  message(name, " ", packageVersion(name))
}

model <- example("chapters/13-ml/catboost.Rmd")
check_loss <- with(model$scope, {
  stopifnot(length(train) == 350L, length(test) == 150L,
            length(intersect(train, test)) == 0L,
            length(y) == nrow(x), setequal(c(train, test), seq_along(y)))
  # Cross-check the printed log loss using the binomial mass function.
  check <- function(rows, pool) {
    p <- predict_p(pool)
    stopifnot(length(rows) == length(p), all(is.finite(p)))
    -mean(dbinom(y[rows], 1, p, log = TRUE))
  }
  c(train = check(train, learn), test = check(test, hold), fair_coin = log(2))
})
stopifnot(isTRUE(all.equal(model$scope$score, check_loss, tolerance = 1e-12)))
for (value in check_loss) {
  stopifnot(grepl(sprintf("%.4f", value), model$prose, fixed = TRUE))
}

rollout <- example("chapters/05-power/power-stepped-wedge.Rmd")
for (switches in list(c(2, 1, 2, 1, 2), c(1, 1, 4, 1, 1))) {
  # Independently construct a period-adjusted model for the 48 cell means.
  exposure <- outer(rep(seq_along(switches), switches), 0:5, "<=") * 1
  stopifnot(all(dim(exposure) == c(8, 6)),
            all(exposure == swCRTdesign::swDsn(clusters = switches)$swDsn))
  period <- rep(1:6, 8)
  X <- cbind(diag(6)[period, ], intervention = as.vector(t(exposure)))
  V <- kronecker(diag(8), diag(0.95 / 20, 6) + 0.05)
  se <- sqrt(solve(crossprod(X, solve(V, X)))[7, 7])
  z <- 0.3 / se
  bound <- qnorm(.975)
  expected <- pnorm(-bound - z) + pnorm(bound - z, lower.tail = FALSE)
  observed <- rollout$scope$power_at(switches)
  stopifnot(length(observed) == 1L, abs(observed - expected) < 1e-10,
            grepl(sprintf("%.4f", expected), rollout$prose, fixed = TRUE))
  print(c(se = se, gls = expected, reported = unname(observed)), digits = 12)
}
