# Dataset Documentation

## Dataset
Brazilian E-Commerce Public Dataset by Olist

## Source
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Data Description
This dataset contains anonymized real commercial e-commerce transactions
from Olist, a Brazilian e-commerce platform.

The dataset covers approximately 100,000 orders from 2016 to 2018.

## Source Files
The original dataset contains 9 CSV files:

- customers
- geolocation
- order_items
- order_payments
- order_reviews
- orders
- products
- sellers
- product_category_name_translation

## Data Usage
All 9 original CSV files are planned to be ingested in the Snowflake RAW layer.
Only selected datasets will be transformed into STAGING and MART layers
based on the project's analytical requirements.

## License
CC BY-NC-SA 4.0

https://creativecommons.org/licenses/by-nc-sa/4.0/

Dataset attribution:
Brazilian E-Commerce Public Dataset by Olist, provided via Kaggle.

## Notes
- The dataset is anonymized.
- Original CSV files are not stored in this GitHub repository.
- Users must download the dataset from the original source.
- This project is intended for educational and portfolio purposes.

