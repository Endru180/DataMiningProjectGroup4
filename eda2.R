library()
df <- read.csv("./credit_card_fraud_detection_500k.csv",na.strings=c(""),stringsAsFactors=TRUE)#sep = ,
View(df)
View(df_cleaned)
#convert time(chr to timestamp)
df$transaction_time <- as.POSIXct(df$transaction_time, format="%Y-%m-%d %H:%M:%S")


#no missing values
is.na(df)
complete.cases(df)

df[!complete.cases((df)),]

duplicated(df)

df_cleaned <- df[!duplicated(df),]

#view summary
summary<- summary(df_cleaned)
View(summary)

#view aggregate
aggregate(transaction_amount ~ is_fraud, df_cleaned,FUN=mean)
aggregate(transaction_amount ~ is_fraud, df_cleaned,FUN=median)
#mean and median of transaction_amount slightly higher on fraud than non-fraud

#get subsets
not_fraud <- subset(df_cleaned, is_fraud == 0)$account_tenure_years
fraud <- subset(df_cleaned, is_fraud == 1)$account_tenure_years
result <- t.test(fraud, not_fraud, var.equal = FALSE)
print(result)


# Welch Two Sample t-test
# transaction_amount before filtering
# data:  fraud and not_fraud
# t = 2.1791, df = 12175, p-value = 0.02934
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   0.4215321 7.9695713
# sample estimates:
#   mean of x mean of y 
# 152.2641  148.0685 
# statistically significant difference in means

# Welch Two Sample t-test
# transaction_amount after filtering to 5% and 95%
# data:  fraud and not_fraud
# t = -2.0355, df = 11017, p-value = 0.04182
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   -3.73002289 -0.07031923
# sample estimates:
#   mean of x mean of y 
# 119.4311  121.3313 


# Welch Two Sample t-test
# distance_from_home
# data:  fraud and not_fraud
# t = 2.1623, df = 12185, p-value = 0.03062
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   0.03980614 0.81190975
# sample estimates:
#   mean of x mean of y 
# 20.36918  19.94332 

# Welch Two Sample t-test
# risk_score
# data:  fraud and not_fraud
# t = 38.23, df = 12102, p-value < 2.2e-16
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   4.698738 5.206617
# sample estimates:
#   mean of x mean of y 
# 34.09974  29.14707 

# Welch Two Sample t-test
# monthly_spend
# data:  fraud and not_fraud
# t = 38.23, df = 12102, p-value < 2.2e-16
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   4.698738 5.206617
# sample estimates:
#   mean of x mean of y 
# 34.09974  29.14707 

# Welch Two Sample t-test
# previous_transaction_gap
# data:  fraud and not_fraud
# t = -1.7293, df = 12248, p-value = 0.08379
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   -6.1748408  0.3864613
# sample estimates:
#   mean of x mean of y 
# 176.7699  179.6640 

# Welch Two Sample t-test
# customer_age
# data:  fraud and not_fraud
# t = -0.1889, df = 12250, p-value = 0.8502
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   -0.3584847  0.2954630
# sample estimates:
#   mean of x mean of y 
# 48.47517  48.50668 

# Welch Two Sample t-test
# account_tenure_years
# data:  fraud and not_fraud
# t = -0.063473, df = 12241, p-value = 0.9494
# alternative hypothesis: true difference in means is not equal to 0
# 95 percent confidence interval:
#   -0.1068785  0.1001739
# sample estimates:
#   mean of x mean of y 
# 10.25433  10.25768 

#print histograms of transaction_amount, 
#distance_from_home, previous_transaction and risk_score

#remove outliers later

ta_bounds <- quantile(df_cleaned$transaction_amount, probs = c(0.05, 0.95), na.rm = TRUE)

print(ta_bounds)
filtered_df <- df_cleaned[df_cleaned$transaction_amount >= ta_bounds[1] & df_cleaned$transaction_amount <= ta_bounds[2], ]
filtered_df
hist(filtered_df, xlab = "No.of Articles ",
     col = "green", border = "black")

not_fraud <- subset(filtered_df, is_fraud == 0)$transaction_amount
fraud <- subset(filtered_df, is_fraud == 1)$transaction_amount
result <- t.test(fraud, not_fraud, var.equal = FALSE)
print(result)

hist(not_fraud, xlab = "No.of Articles ",
     col = "lightblue", border = "black")

hist(fraud, xlab = "No.of Articles ",
     col = "red", border = "black")

n <- length(filtered_df)
mean_data <- mean(filtered_df)
sd_data <- sd(filtered_df)

skewness_value <- (n * sum((filtered_df - mean_data)^3)) / ((n - 1) * (n - 2) * sd_data^3)
print(skewness_value)

# filtered_df$transaction_amount skewness
# [1] 1.369848

# filtered_df$distance_from_home skewness
# 2.001106

# filtered_df$previous_transaction_gap skewness
# 0.8347687

# filtered_df$risk_score skewness
# 1.249429

# recommended: unskew these columns using log normalization

filtered_df <- df_cleaned[
  df_cleaned$risk_score >= ta_bounds[1] &
    df_cleaned$risk_score <= ta_bounds[2], ]$risk_score

summary(df_cleaned$merchant_risk_level)

m_risk <-subset(df_cleaned, select = c(international_transaction,is_fraud))
m_risk
risks <- c('Declined','Approved')

m_risk$transaction_status <-as.integer(factor(m_risk$transaction_status, levels = risks, ordered = TRUE))-1


#get subsets
not_fraud <- subset(m_risk, is_fraud == 0)$international_transaction
fraud <- subset(m_risk, is_fraud == 1)$international_transaction
result <- t.test(fraud, not_fraud, var.equal = FALSE)
print(result)

#transaction status

#print columns
print(colnames(df))

