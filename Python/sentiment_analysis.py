
import pandas as pd
import nltk
from nltk.sentiment import SentimentIntensityAnalyzer


# Step 1: Initialize VADER sentiment analyzer
try:
    sia = SentimentIntensityAnalyzer()
except LookupError:
    nltk.download('vader_lexicon')
    sia = SentimentIntensityAnalyzer()


# Step 2: Load dataset
df = pd.read_csv('data/reviews.csv')


# Step 3: Calculate sentiment score
df['sentiment_score'] = df['review_text'].apply(
    lambda review: sia.polarity_scores(str(review))['compound']
)


# Step 4: Classify sentiment
def get_sentiment(score):
    if score >= 0.05:
        return 'Positive'
    elif score <= -0.05:
        return 'Negative'
    else:
        return 'Neutral'


df['sentiment'] = df['sentiment_score'].apply(get_sentiment)


# Step 5: Compare sentiment with star rating
def get_rating_sentiment(rating):
    if rating >= 4:
        return 'Positive'
    elif rating <= 2:
        return 'Negative'
    else:
        return 'Neutral'


df['rating_sentiment'] = df['rating'].apply(
    get_rating_sentiment
)


# Step 6: Identify mismatches
df['mismatch'] = df['sentiment'] != df['rating_sentiment']


# Step 7: Display sentiment results
print("\nSentiment Analysis Results:")

print(
    df[['review_text', 'rating', 'sentiment_score',
        'sentiment', 'rating_sentiment', 'mismatch']].head(10)
)

print("\nSentiment Distribution:")
print(df['sentiment'].value_counts())


# Step 8: Display mismatched reviews
print("\nRating and Sentiment Mismatches:")

print(
    df[df['mismatch']][
        ['review_text', 'rating', 'sentiment',
         'rating_sentiment']
    ]
)


# Step 9: Customer Review Theme Analysis

def get_theme(review):

    review = str(review).lower()

    themes = {
        'Delivery': [
            'delivery', 'shipping', 'late', 'arrived',
            'package', 'courier', 'shipment'
        ],

        'Quality': [
            'quality', 'damaged', 'broken', 'defect',
            'poor', 'expectations'
        ],

        'Support': [
            'support', 'service', 'customer care',
            'respond', 'response', 'help'
        ],

        'Price': [
            'price', 'cost', 'expensive', 'cheap',
            'money', 'value', 'worth'
        ],

        'Packaging': [
            'packaging', 'package'
        ],

        'Returns & Refunds': [
            'refund', 'return', 'wrong item'
        ],

        'General Experience': [
            'average experience', 'nothing special',
            'terrible experience', 'will not buy again'
        ]
    }

    matched_themes = []

    for theme, keywords in themes.items():
        if any(word in review for word in keywords):
            matched_themes.append(theme)

    return ', '.join(matched_themes) if matched_themes else 'Other'


df['theme'] = df['review_text'].apply(get_theme)


# Step 10: Investigate reviews classified as Other
other_reviews = df[df['theme'] == 'Other']

print("\nReviews Classified as Other:")
print(other_reviews['review_text'].value_counts())


# Step 11: Display theme analysis
print("\nCustomer Review Theme Analysis:")
print(df['theme'].value_counts())


# Step 12: Negative reviews by theme
negative_reviews = df[df['sentiment'] == 'Negative']

print("\nNegative Reviews by Theme:")
print(negative_reviews['theme'].value_counts())


# Step 13: Average rating by theme
print("\nAverage Rating by Theme:")

print(
    df.groupby('theme')['rating']
    .mean()
    .round(2)
    .sort_values()
)


# Step 14: Theme-wise Sentiment Analysis

# Separate reviews that belong to multiple themes
theme_data = df.assign(
    theme=df['theme'].str.split(', ')
).explode('theme')


# Count Positive, Negative and Neutral reviews
theme_sentiment = pd.crosstab(
    theme_data['theme'],
    theme_data['sentiment']
)

print("\nTheme-wise Sentiment Analysis:")
print(theme_sentiment)


# Calculate sentiment percentages for each theme
theme_percentage = (
    theme_sentiment.div(
        theme_sentiment.sum(axis=1), axis=0
    ) * 100
).round(2)

print("\nTheme-wise Sentiment Percentage:")
print(theme_percentage)


# Step 15: Export Analysis Results

# Complete analysis
df.to_csv(
    'output/review_analysis.csv',
    index=False
)

# Mismatched reviews
df[df['mismatch']].to_csv(
    'output/sentiment_mismatches.csv',
    index=False
)

# Theme-wise sentiment counts
theme_sentiment.to_csv(
    'output/theme_sentiment_analysis.csv'
)

# Theme-wise sentiment percentages
theme_percentage.to_csv(
    'output/theme_sentiment_percentage.csv'
)


print("\nAll analysis files exported successfully!")
print("Analysis completed successfully!")
