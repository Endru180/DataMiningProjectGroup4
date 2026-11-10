# library()


df <- read.csv("./credit_card_fraud_detection_500k.csv",na.strings=c(""),stringsAsFactors=TRUE)#sep = ,
View(df)

#convert time(chr to timestamp)
df$transaction_time <- as.POSIXct(df$transaction_time, format="%Y-%m-%d %H:%M:%S")


#no missing values
is.na(df)

#check complete cases
complete.cases(df)

#useless
# df[!complete.cases((df)),]

#check for duplication
duplicated(df)


#clean df where df is not
df_cleaned <- df[!duplicated(df),]
View(df_cleaned)

#view summary
summary<- summary(df_cleaned)
print(summary)

#view aggregate
#see the average amount of transactions
aggregate(transaction_amount ~ is_fraud, df_cleaned,FUN=mean)
aggregate(transaction_amount ~ is_fraud, df_cleaned,FUN=median)

#conclusion
#mean and median of transaction_amount slightly higher on fraud than non-fraud

#get t-tests on fraud and not fraud
#cols to test: transaction_amount, distance_from_home, 
#risk_score, monthly_spend, previous_transaction_gap, 
#customer_age, account_tenure_years


#contains integer or double values
column_test_1<- c('transaction_amount', 'distance_from_home','daily_transaction_count','risk_score', 'monthly_spend', 'previous_transaction_gap','customer_age', 'account_tenure_years','is_fraud')

#create subset
integer_subset=subset(df_cleaned,select=column_test_1)
# View(integer_subset)

# use writeLines() to write to txt file

#test iterator
for(i in colnames(integer_subset)){
  # print(integer_subset[,i])
  #write(sentence1, file="file1.txt",append=TRUE)
  if(i=="is_fraud"){
    next
  }else{
    
    #perform t-test
    not_fraud <- subset(integer_subset, is_fraud == 0)[,i]
    fraud <- subset(integer_subset, is_fraud == 1)[,i]
    print(i)
    result <- t.test(fraud, not_fraud, var.equal = FALSE, alpha=0.05)
    #check at 0.05 sig level
    result["p.value"]
    #print to file
    chars <- paste(capture.output(print(result)))
    write(i, file="welcht_test_nums.txt",append=TRUE)
    write(chars, file="welcht_test_nums.txt",append=TRUE)
    print(result["p.value"])
    if(result["p.value"]<=0.05){
      write("Reject h0, accept h1, statistically significant", file="welcht_test_nums.txt",append=TRUE)
    }else{
      write("Keep h0, not statistically significant", file="welcht_test_nums.txt",append=TRUE)
    }
    
  }
  
}


# ta_bounds <- quantile(df_cleaned$transaction_amount, probs = c(0.05, 0.95), na.rm = TRUE)
# 
# print(ta_bounds)
# filtered_df <- df_cleaned[df_cleaned$transaction_amount >= ta_bounds[1] & df_cleaned$transaction_amount <= ta_bounds[2], ]
# filtered_df
# 
# not_fraud <- subset(filtered_df, is_fraud == 0)$transaction_amount
# fraud <- subset(filtered_df, is_fraud == 1)$transaction_amount
# result <- t.test(fraud, not_fraud, var.equal = FALSE)
# print(result)


#print histograms of transaction_amount,
#distance_from_home, previous_transaction and risk_score

#remove outliers later
#draw pie chart of how many are frauds
fraud_counts <- table(df_cleaned$is_fraud)
fraud_counts

pie(
  fraud_counts,
  main="Fraud vs Not Fraud Percentages",
  labels=paste(signif((fraud_counts/sum(fraud_counts))*100,3),"%"),
  col = c('cyan','red')
)

legend_labels <- c("Fraud","Not Fraud")
legend(
  x = "topleft",
  legend_labels,
  fill=rainbow(length(fraud_counts)),
  cex=0.5
)

hist(not_fraud, 
     col = "lightblue", border = "black")

hist(fraud, 
     col = "red", border = "black")

#skewness

#reuse column_test_1 and integer_subset
n <- length(df_cleaned)
for(i in colnames(integer_subset)){
  # print(integer_subset[,i])
  #write(sentence1, file="file1.txt",append=TRUE)
  if(i=="is_fraud"){
    next
  }else{
    mean_data <- mean(integer_subset[,i])
    sd_data <- sd(integer_subset[,i])
    skewness_value <- (n * sum((integer_subset[,i] - mean_data)^3)) / ((n - 1) * (n - 2) * sd_data^3)
    print(i)
    print(skewness_value)
    write(paste(i,skewness_value), file="skewness_nums.txt",append=TRUE)
  }
  #recommended: unskew these columns using log normalization
}

# n <- length(filtered_df)
# mean_data <- mean(filtered_df)
# sd_data <- sd(filtered_df)
# 
# skewness_value <- (n * sum((filtered_df - mean_data)^3)) / ((n - 1) * (n - 2) * sd_data^3)
# print(skewness_value)
# 
# # filtered_df$transaction_amount skewness
# # [1] 1.369848
# 
# # filtered_df$distance_from_home skewness
# # 2.001106
# 
# # filtered_df$previous_transaction_gap skewness
# # 0.8347687
# 
# # filtered_df$risk_score skewness
# # 1.249429
# 
# # recommended: unskew these columns using log normalization
# 
# filtered_df <- df_cleaned[
#   df_cleaned$risk_score >= ta_bounds[1] &
#     df_cleaned$risk_score <= ta_bounds[2], ]$risk_score
#

#
summary(df_cleaned$merchant_risk_level)

m_risk <-subset(df_cleaned, select = c(merchant_risk_level,is_fraud))
m_risk
risks <- c('High','Medium','Low')

m_risk$transaction_status <-as.integer(factor(m_risk$transaction_status, levels = risks, ordered = TRUE))-1


# #get subsets
# not_fraud <- subset(m_risk, is_fraud == 0)$international_transaction
# fraud <- subset(m_risk, is_fraud == 1)$international_transaction
# result <- t.test(fraud, not_fraud, var.equal = FALSE)
# print(result)
# 
# #transaction status
# 
# #print columns
# print(colnames(df))

