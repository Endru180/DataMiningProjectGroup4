# library()
library(ggplot2)
library(dplyr)

df <- read.csv("./credit_card_fraud_detection_500k.csv",na.strings=c(""),stringsAsFactors=TRUE)#sep = ,
View(df)

#convert time(chr to timestamp)
df$transaction_time <- as.POSIXct(df$transaction_time, format="%Y-%m-%d %H:%M:%S")
df$year <- format(df$transaction_time, "%Y")
df$time_of_day <- format(df$transaction_time, "%H")

#clean df where df is not
df_cleaned <- df[!duplicated(df),]
# View(df_cleaned)

#view summary
summary<- summary(df_cleaned)
# Fix: retain the summary object without printing every row.
print(summary)

#view aggregate
#see the average amount of transactions
# aggregate(transaction_amount ~ is_fraud, df_cleaned,FUN=mean)
# aggregate(transaction_amount ~ is_fraud, df_cleaned,FUN=median)

# fraud_counts <- summary(df_cleaned$is_fraud)

#make csv of fraud per international transaction

#international_transaction fraudulent_transaction
#0
#1
# fraud_counts <- table(df_cleaned$is_fraud)
# international <- table(df_cleaned$international_transaction)
# 
# intertrans<-subset(df_cleaned,select=c('international_transaction','is_fraud'))
# fraud_counts_intern<-as.data.frame(table(intertrans))
# 
# # Group by 'group' and calculate the percentage within each group
# result_international <- as.data.frame(fraud_counts_intern %>%
#   group_by(international_transaction ) %>%
#   mutate(percentage = Freq / sum(Freq) * 100))
# 
# intertrans<-subset(df_cleaned,select=c('international_transaction','is_fraud'))

column_test_2<-c('international_transaction',
                 'merchant_risk_level',
                 'risk_score',
                 'transaction_status',
                 'year',
                 'merchant_category',
                 'transaction_type',
                 'payment_method',
                 'device_type',
                 'operating_system',
                 'card_type',
                 'city',
                 'time_of_day')

categorical_fraud_rates <- data.frame()
for(i in column_test_2){
  category_values <- split(df_cleaned$is_fraud,df_cleaned[,i])
  categorical_fraud_rates <- rbind(categorical_fraud_rates,data.frame(
    variable=i,category=names(category_values),
    n=sapply(category_values,length),
    n_fraud=sapply(category_values,sum),
    fraud_rate_pct=100*sapply(category_values,mean)))
}
write.csv(categorical_fraud_rates,"slide_numbers.csv",row.names=FALSE)
