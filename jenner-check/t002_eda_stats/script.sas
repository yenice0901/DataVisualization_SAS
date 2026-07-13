/* numeric_cleaned_data mock: real (already-anonymized, purely numeric) rows
   sampled from this repo's own cleaned_HBP_responses.csv, narrowed to the
   columns the EDA section below reads. */
DATA numeric_cleaned_data;
    INPUT PriceRange_Num ConsumeFreq_Num Brand_Reputation Health_Benefits
          Taste_Flavor Low_Calorie
          S4_trusted_BoostJuice S4_trusted_FarmFresh S4_trusted_Tropicana
          S4_trusted_VSoy S4_trusted_Yeos S4_trusted_Youmie
          S4_rank_Price_Num S4_rank_BrandReputation_Num S4_rank_ProductTaste_Num
          S4_rank_Packaging_Num S1_gender_Num S5_lowCalorie_Num;
    DATALINES;
4 4 1 0 0 0 1 0 1 0 0 0 5 3 4 1 1 1
3 3 1 0 0 0 1 0 0 0 0 0 3 2 4 5 2 2
3 3 1 1 0 0 0 1 1 1 1 0 1 5 2 4 1 5
4 3 1 1 0 1 1 0 1 1 0 1 1 4 2 5 2 1
3 1 1 1 0 1 0 1 0 0 0 0 1 4 2 5 2 3
4 3 1 1 1 1 1 1 0 1 1 0 4 3 5 1 2 2
1 3 1 1 1 1 1 0 0 1 0 0 2 4 1 5 2 2
4 4 1 1 1 1 1 1 0 0 0 0 2 3 4 1 2 2
4 1 1 1 1 1 1 1 0 1 0 0 3 4 1 5 2 2
3 3 1 1 1 0 1 1 0 0 0 0 2 1 3 4 2 2
3 4 1 0 1 0 1 1 0 0 0 0 3 4 1 5 2 2
2 3 1 0 1 0 1 1 1 0 1 0 1 3 2 5 2 2
1 4 1 0 1 0 0 0 0 1 1 1 2 4 1 3 2 3
4 4 1 0 1 0 1 1 0 0 0 1 2 1 3 5 2 5
2 4 1 0 1 0 0 1 0 1 0 0 2 3 1 5 2 5
1 2 1 0 1 0 1 0 0 1 1 1 3 2 1 4 2 2
2 3 1 0 1 0 1 0 1 0 0 0 2 3 1 5 2 5
3 1 1 0 1 0 1 1 0 0 0 0 1 2 5 3 2 4
3 2 1 1 0 0 1 0 1 0 0 0 4 2 5 1 2 2
4 3 1 1 0 0 1 0 0 0 0 0 2 3 5 4 2 1
;
RUN;

/*--------------------------- Exploratory Data Analysis -------------------------*/

/* 1. Descriptive Statistics */
PROC MEANS DATA=numeric_cleaned_data MEAN STDDEV MIN MAX;
    VAR PriceRange_Num ConsumeFreq_Num Brand_Reputation Health_Benefits;
RUN;

/* 2. Correlation Analysis */
PROC CORR DATA=numeric_cleaned_data;
    VAR PriceRange_Num ConsumeFreq_Num Brand_Reputation Taste_Flavor Low_Calorie;
RUN;

/*3.Frequency Analysis*/
/* Hypothesis 1 (H1): Price sensitivity significantly influences the choice of beverage brands among consumers. */
PROC FREQ DATA=numeric_cleaned_data;
    TABLES PriceRange_Num * (S4_trusted_BoostJuice S4_trusted_FarmFresh
                                S4_trusted_Tropicana S4_trusted_VSoy
                                S4_trusted_Yeos S4_trusted_Youmie) / CHISQ;
RUN;

PROC FREQ DATA=numeric_cleaned_data;
    TABLES PriceRange_Num S4_rank_Price_Num;
RUN;


/* Hypothesis 2 (H2): Brand reputation has a stronger influence on customer purchasing decisions compared to product taste or packaging. */
PROC FREQ DATA=numeric_cleaned_data;
    TABLES S4_rank_BrandReputation_Num S4_rank_ProductTaste_Num S4_rank_Packaging_Num;
RUN;

/* Hypothesis 3 (H3): Female consumers are more likely to prefer low-calorie beverage options compared to male consumers. */
PROC FREQ DATA=numeric_cleaned_data;
    TABLES S1_gender_Num * S5_lowCalorie_Num / CHISQ;
RUN;
