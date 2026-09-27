library(ggplot2)
library(dplyr)
library(plotly)


df <- read.csv('./credit_card_fraud_detection_500k.csv')
View(df)
head(df,n=5)

#draw pie chart of how many are frauds
fraud_counts <- table(df$is_fraud)
fraud_counts

pie(
  fraud_counts,
  main="Fraud vs Not Fraud Percentages",
  labels=paste(signif((fraud_counts/sum(fraud_counts))*100,3),"%"),
  col = rainbow(length(fraud_counts))
)

legend_labels <- c("Not Fraud","Fraud")
legend(
  x = "topleft",
  legend_labels,
  fill=rainbow(length(fraud_counts)),
  cex=0.5
)
#split into fraud and not fraud sets