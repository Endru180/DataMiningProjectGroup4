# library()
library(ggplot2)


df <- read.csv("./credit_card_fraud_detection_500k.csv",na.strings=c(""),stringsAsFactors=TRUE)#sep = ,
# View(df)
# Fix: do not print all 500,000 rows in batch output.
cat("Rows:",nrow(df),"\n")

#convert time(chr to timestamp)
df$transaction_time <- as.POSIXct(df$transaction_time, format="%Y-%m-%d %H:%M:%S")


#no missing values
# is.na(df)
# Fix: print only the total missing-value count.
cat("Missing values:",sum(is.na(df)),"\n")

#check complete cases
# complete.cases(df)
# Fix: print only the number of incomplete rows.
cat("Incomplete rows:",sum(!complete.cases(df)),"\n")

#useless
# df[!complete.cases((df)),]

#check for duplication
# duplicated(df)
# Fix: print only the duplicate-row count.
cat("Duplicate rows:",sum(duplicated(df)),"\n")


#clean df where df is not
df_cleaned <- df[!duplicated(df),]
# View(df_cleaned)

#view summary
summary<- summary(df_cleaned)
# print(summary)
# Fix: retain the summary object without printing every row.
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
# Fix: remove old result files before writing so reruns do not duplicate output.
if(file.exists("welcht_test_nums.txt")) file.remove("welcht_test_nums.txt")
for(i in colnames(integer_subset)){
  # print(integer_subset[,i])
  #write(sentence1, file="file1.txt",append=TRUE)
  if(i=="is_fraud"){
    next
  }else{
    
    #perform t-test
    not_fraud <- subset(integer_subset, is_fraud == 0)[,i]
    fraud <- subset(integer_subset, is_fraud == 1)[,i]
    # print(i)
    # result <- t.test(fraud, not_fraud, var.equal = FALSE, alpha=0.05)
    # Fix: alpha is not a t.test argument.
    result <- t.test(fraud, not_fraud, var.equal = FALSE)
    #check at 0.05 sig level
    result["p.value"]
    #print to file
    chars <- paste(capture.output(print(result)))
    write(i, file="welcht_test_nums.txt",append=TRUE)
    write(chars, file="welcht_test_nums.txt",append=TRUE)
    # print(result["p.value"])
    if(result["p.value"]<=0.05){
      write("Reject h0, accept h1, statistically significant", file="welcht_test_nums.txt",append=TRUE)
    }else{
      write("Keep h0, not statistically significant", file="welcht_test_nums.txt",append=TRUE)
    }
    
  }
  
}

#show correlation matrix
corr_num<-cor(integer_subset)

# install.packages("corrplot")
# library("corrplot")
# corrplot(corr_num, method="pie",title="Correlation Matrix of Numerical Variables")
# Fix: corrplot is optional; the correlation matrix is still computed above.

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

# hist(not_fraud, 
#      col = "lightblue", border = "black")
# hist(fraud, 
#      col = "red", border = "black")
# Fix: fraud and not_fraud were overwritten by the last t-test iteration.
# Plot each numeric column separately with density and explicit labels.
for(i in column_test_1[column_test_1!="is_fraud"]){
  png(paste0("plots/density_",i,".png"),width=900,height=700)
  not_fraud_values <- df_cleaned[df_cleaned$is_fraud==0,i]
  fraud_values <- df_cleaned[df_cleaned$is_fraud==1,i]
  plot(density(not_fraud_values),col="lightblue",lwd=2,
       main=paste("Density of",i,"by fraud status"),
       xlab=i,ylab="Density")
  lines(density(fraud_values),col="red",lwd=2)
  legend("topright",legend=c("Not fraud","Fraud"),
         col=c("lightblue","red"),lwd=2)
  dev.off()
}

#skewness

#reuse column_test_1 and integer_subset
# n <- length(df_cleaned)
# Fix: length(data.frame) is the number of columns; use the row count.
n <- nrow(df_cleaned)
if(file.exists("skewness_nums.txt")) file.remove("skewness_nums.txt")
for(i in colnames(integer_subset)){
  # print(integer_subset[,i])
  #write(sentence1, file="file1.txt",append=TRUE)
  if(i=="is_fraud"){
    next
  }else{
    mean_data <- mean(integer_subset[,i])
    sd_data <- sd(integer_subset[,i])
    skewness_value <- (n * sum((integer_subset[,i] - mean_data)^3)) / ((n - 1) * (n - 2) * sd_data^3)
    # print(i)
    # print(skewness_value)
    write(paste(i,skewness_value), file="skewness_nums.txt",append=TRUE)
  }
  #recommended: unskew these columns using log normalization
}

# n <- length(filtered_df)
# Outlier check: retain all rows and report IQR extremes by fraud status.
outlier_summary <- data.frame()
for(i in column_test_1[column_test_1!="is_fraud"]){
  bounds <- quantile(df_cleaned[,i],c(0.25,0.75),na.rm=TRUE)
  iqr_value <- bounds[2]-bounds[1]
  outlier_flag <- !is.na(df_cleaned[,i]) &
    (df_cleaned[,i] < bounds[1]-1.5*iqr_value |
       df_cleaned[,i] > bounds[2]+1.5*iqr_value)
  outlier_summary <- rbind(outlier_summary,data.frame(
    variable=i,outlier_count=sum(outlier_flag),
    fraud_count=sum(df_cleaned$is_fraud[outlier_flag]),
    fraud_percent_among_outliers=if(sum(outlier_flag)>0)
      100*mean(df_cleaned$is_fraud[outlier_flag]) else 0))
  boxplot(df_cleaned[,i]~df_cleaned$is_fraud,
          main=paste("Boxplot of",i),xlab="Fraud status",ylab=i,
          names=c("Not fraud","Fraud"),col=c("lightblue","red"))
}
write.csv(outlier_summary,"outlier_summary.csv",row.names=FALSE)

# The old trimming experiment remains commented above; no outliers are removed.
# filtered_df <- df_cleaned[df_cleaned$transaction_amount >= ta_bounds[1] &
#   df_cleaned$transaction_amount <= ta_bounds[2], ]
# mean(filtered_df$transaction_amount)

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
# summary(df_cleaned$merchant_risk_level)
# 
# m_risk <-subset(df_cleaned, select = c(merchant_risk_level,is_fraud))
# m_risk$merchant_risk_level[1:10]
# 
# risks <- c('Low','Medium','High')
# 
# m_risk$merchant_risk_level <-as.integer(factor(m_risk$merchant_risk_level, levels = risks, ordered = TRUE))-1
# m_risk$merchant_risk_level[1:10]
# # #get subsets
# not_fraud <- subset(m_risk, is_fraud == 0)$merchant_risk_level
# fraud <- subset(m_risk, is_fraud == 1)$merchant_risk_level
# result <- t.test(fraud, not_fraud, var.equal = FALSE)
# print(result)

#categorical data handling
# print(colnames(df_cleaned))
# library(nestedcv)
# column_test_2<-c(
#   'card_present','international_transaction','is_fraud')
# Fix: analyze all seven requested categorical columns without requiring nestedcv.
column_test_2<-c('merchant_category','transaction_type','payment_method',
  'device_type','operating_system','browser','card_type')

#create subset
# cat_subset=subset(df_cleaned,select=column_test_2)
# View(cat_subset)

#onehot_encode
#for i in colnames cat_subset
# one hot encode the column, get one_hot_encoded_data
#add these new columns to the cat_subset_ohe

# one_hot_encoded_data<-as.data.frame(one_hot(cat_subset))
# View(one_hot_encoded_data)

# #corr test
#split in half so it would fit?

# corr_cat<-cor(one_hot_encoded_data)
# install.packages("corrplot")
# library("corrplot")
# corrplot(corr_cat, tl.cex = 0.4,method="pie", title='Correlation Matrix of Categorical Variables')

categorical_fraud_rates <- data.frame()
for(i in column_test_2){
  category_values <- split(df_cleaned$is_fraud,df_cleaned[,i])
  categorical_fraud_rates <- rbind(categorical_fraud_rates,data.frame(
    variable=i,category=names(category_values),
    transaction_count=sapply(category_values,length),
    fraud_count=sapply(category_values,sum),
    fraud_percent=100*sapply(category_values,mean)))
}
write.csv(categorical_fraud_rates,"categorical_fraud_rates.csv",row.names=FALSE)
ggsave("plots/categorical_fraud_rates.png",
  ggplot(categorical_fraud_rates,aes(reorder(category,fraud_percent),fraud_percent,fill=category))+
    geom_col(show.legend=FALSE)+coord_flip()+facet_wrap(~variable,scales="free",ncol=2)+
    labs(title="Fraud percentage by category",x="Category",y="Fraud rate (%)")+theme_minimal(),
  width=13,height=12,dpi=120)

#ordinal variables nonencoded yet
print(colnames(df_cleaned))
column_ord<-c('merchant_risk_level','transaction_status','is_fraud')
ord_subset<-subset(df_cleaned,select=column_ord)
View(ord_subset)


risks <- c('Low','Medium','High')

ord_subset$merchant_risk_level <-as.integer(
  factor(
    ord_subset$merchant_risk_level,
    levels = risks,
    ordered = TRUE)
  )

summary(ord_subset$transaction_status)
# risks <- c('Approved','Declined')
# ord_subset$transaction_status <-as.integer(
#   factor(ord_subset$transaction_status,levels=risks,ordered=TRUE))
# Fix: use one binary coding consistently: Approved=1, Declined=0.
ord_subset$transaction_status <-as.integer(ord_subset$transaction_status=='Approved')

corr_ord<-cor(ord_subset)
# install.packages("corrplot")
# library("corrplot")
# corrplot(corr_ord,method="pie", title='Correlation Matrix of Ordinal Variables')

#explore relationship between merchant_risk_level and risk_score
merch_risk_subset<-subset(df_cleaned,select=c('merchant_risk_level','risk_score','is_fraud'))
# merch_risk_subset
# Fix: keep the subset for the boxplot without printing all rows.
summary(merch_risk_subset)
boxplot(risk_score ~ merchant_risk_level,data=merch_risk_subset, main="Merchant Risk Level by Risk Score",
        # xlab="Merchant Risk Score",
        # Fix: the x variable is merchant risk level.
        xlab="Merchant Risk Level",
        ylab="Risk Score",
        col=c('red','cyan','yellow'))

#explore relationship between international_transaction and risk_score
intern_subset<-subset(df_cleaned,select=c('international_transaction','risk_score','is_fraud'))
# intern_subset
# Fix: keep the subset for the boxplot without printing all rows.
summary(intern_subset)
boxplot(risk_score ~ international_transaction,data=intern_subset, main="International Transaction by Risk Score",
        xlab="International Transaction?",
        ylab="Risk Score",
        names=c('No','Yes'),
        col=c('cyan','red'))

#see number of fraud by country
country_fraud<- subset(df_cleaned, select=c('country','is_fraud'))
country_fraud_count_country <- table(country_fraud$country)
country_fraud_count_fraud <- table(country_fraud$is_fraud,country_fraud$country)[2,]

country_fraud_percent <- round(
  (country_fraud_count_fraud / country_fraud_count_country)*100,2
)

country_fraud_percent<-sort(country_fraud_percent, decreasing=TRUE)

pie(
  country_fraud_percent,
  labels=paste0(names(country_fraud_percent)," (",country_fraud_percent,"%)"),
  #will print out vanilla (35%)
  col=rainbow(length(country_fraud_percent)),
  main="Countries by % of Fraudulent Transactions in Country"
)

#see number of fraud by city
city_fraud<-subset(df_cleaned, select=c('city','is_fraud'))
city_fraud_count_city <- table(city_fraud$city)
city_fraud_count_fraud <- table(city_fraud$is_fraud,city_fraud$city)[2,]

city_fraud_percent <- round(
  (city_fraud_count_fraud / city_fraud_count_city)*100,2
)

# city_fraud_percent<-sort(city_fraud_percent, decreasing=TRUE)
# top_city<-city_fraud_percent[1:10]
# top_city<-c(top_city, other=sum(city_fraud_percent[-(1:10)]))
# pie(top_city,labels=paste0(names(top_city)," (",top_city,"%)"),
#     col=rainbow(length(top_city)),main="City by % of Fraudulent Transactions in City")
# Fix: city percentages have different denominators, so do not sum them into "other".
city_fraud_data<-data.frame(city=names(city_fraud_percent),
                            fraud_percent=as.numeric(city_fraud_percent))
overall_fraud_rate<-100*mean(df_cleaned$is_fraud)
write.csv(city_fraud_data[order(-city_fraud_data$fraud_percent),],
          "city_fraud_rates.csv",row.names=FALSE)
ggsave("plots/city_fraud_rates.png",
  ggplot(city_fraud_data,aes(reorder(city,fraud_percent),fraud_percent))+
    geom_col(fill="steelblue")+coord_flip()+
    geom_hline(yintercept=overall_fraud_rate,linetype="dashed",colour="red")+
    labs(title="City by % of Fraudulent Transactions in City",x="City",y="Fraud rate (%)")+
    theme_minimal(),width=11,height=9,dpi=120)

# Fraud percentage by hour.
df_cleaned$hours<-as.integer(format(df_cleaned$transaction_time,format="%H"))
fraud_by_hour<-aggregate(is_fraud~hours,df_cleaned,mean)
fraud_by_hour$fraud_percent<-100*fraud_by_hour$is_fraud
write.csv(fraud_by_hour[c("hours","fraud_percent")],"fraud_by_hour.csv",row.names=FALSE)

#show fraud by category
