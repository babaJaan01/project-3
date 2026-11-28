# Downloads the full Complete Journey transactions (the package only ships a sample)
# and saves everything as RDS in data/. Run from the repository root.
library(completejourney)
dir.create("data", showWarnings = FALSE)
saveRDS(get_transactions(), "data/transactions.rds")
saveRDS(demographics, "data/demographics.rds")
saveRDS(products, "data/products.rds")
