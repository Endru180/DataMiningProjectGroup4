# Credit Card Detection Project EDA

This uses the credit card dataset 
Credit Card Fraud Detection (500K Transactions)
found here:
https://www.kaggle.com/datasets/kuldeepjangra/credit-card-fraud-detection-500k-transactions/code

This branch is for carrying out the initial EDA for the csv file, carried out in Rstudio (2026.09.0) and Altair AI Studio (2026.1.1).

How to Open and Read processes folder:
Download the above csv file and store it on your device.

Use git pull to access this repository.

Download and install any version of Altair AI Studio (check the below link for installation instructions)
https://docs.rapidminer.com/latest/studio/installation/index.html

Click on File-> Import Data -> My Computer -> select the csv file above as the file path to import, then select Import. This imports the csv file as a proper dataset.

Go to Repository->Local->processes->copy paste the contents of the processes folder from the repository into the processes in Local.

After deliberation we have decided to discard transaction_type as it is only known after a transaction has occurred.