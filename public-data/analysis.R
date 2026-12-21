s <- datasets::sleep
p <- xtabs(~ ID + group, s)
g <- datasets::ToothGrowth
w <- datasets::ChickWeight
h <- xtabs(~ Chick + Time, w)
stopifnot(ncol(p) == 2, all(p <= 1), all(h <= 1))
result <- data.frame(
  Study = c("Sleep", "Teeth", "Weight"),
  Rows = c(nrow(s), nrow(g), nrow(w)),
  Units = c(nrow(p), nrow(g), nrow(h)),
  Eligible = c(sum(rowSums(p) == 2), sum(g$dose == 1),
               sum(rowSums(h[, c("0", "21")]) == 2))
)
write.csv(result, "results.csv", row.names = FALSE)
print(result)
png("comparison.png", width = 1680, height = 870, res = 175,
    bg = "#f4f7f8", pointsize = 12)
par(mar = c(4, 5, 3, 1), las = 1, fg = "#355670",
    col.lab = "#153451", col.axis = "#355670", col.main = "#153451",
    bty = "l", mgp = c(2.8, .75, 0))
ink <- c("#126577", "#be5429", "#5847a3")
par(mfrow = c(1, 3), mar = c(3, 3.2, 3, 1))
for (i in 1:3) {
  y <- unlist(result[i, 2:4])
  x <- barplot(y, col = ink, border = NA, ylim = c(0, max(y)*1.2),
               main = result$Study[i], cex.names = .76)
  text(x, y, labels = y, pos = 3, cex = .88)
}
invisible(dev.off())
