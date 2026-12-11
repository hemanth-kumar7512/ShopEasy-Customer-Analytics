import pandas as pd

df = pd.read_csv('data/reviews.csv')

print("First 5 rows:")
print(df.head())

print("\nColumn Names:")
print(df.columns.tolist())

print("\nDataset Shape:")
print(df.shape)

print("\nDataset Information:")
print(df.info())

print("\nMissing Values:")
print(df.isnull().sum())
