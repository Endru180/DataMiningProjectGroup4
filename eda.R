library(ggplot2)
library(dplyr)
library(plotly)
library(lubridate)

df <- read.csv('./credit_card_fraud_detection_500k.csv')

df$transaction_time <- as.POSIXct(df$transaction_time, format="%Y-%m-%d %H:%M:%S")

data <- as.POSIXct("2021-05-25 12:34:25", format="%Y-%m-%d %H:%M:%S")
data
floor_date(data,unit="day")
df$transaction_date <- as.POSIXct(floor_date(df$transaction_time,unit="day"), format="%Y-%m-%d %H:%M:%S")
View(df)

df$time_elapsed_midnight <- df$transaction_time-df$transaction_date
df$time_elapsed_midnight <- as.numeric(df$time_elapsed_midnight)
df$time_of_occurence <-  format(df$transaction_time, format="%H:%M:%S")
View(df)
head(df,n=5)

df$hours <- hour(df$transaction_time)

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
fraud <- filter(df, is_fraud == 1)
not_fraud <- filter(df, is_fraud == 0)
view(fraud)
view(not_fraud)
fraud_hours<- table(fraud$hours)
not_fraud_hours<- table(not_fraud$hours)
view(fraud_hours)
view(not_fraud_hours)

fraud_try <-select(fraud,transaction_time,city,country)
chicago_fraud <- filter(fraud, city == 'Chicago')
chicago_not_fraud <- filter(not_fraud, city == 'Chicago')
View(chicago_not_fraud)

# 
# cat(format(as.POSIXct(data), "%H:%M:%S"), "\n")
