/* numeric_cleaned_data mock: real (already-anonymized, purely numeric) rows
   sampled from this repo's own cleaned_HBP_responses.csv, narrowed to the
   columns the H1 hypothesis test below reads. */
DATA numeric_cleaned_data;
    INPUT S3_item1_Num S3_item2_Num S3_item3_Num S3_item4_Num
          S4_trusted_BoostJuice S4_trusted_Tropicana S4_trusted_Yeos
          S4_trusted_VSoy S4_trusted_FarmFresh S4_trusted_Youmie;
    DATALINES;
4 4 4 4 1 1 0 0 0 0
5 5 4 4 1 0 0 0 0 0
5 4 3 4 0 1 1 1 1 0
4 5 5 2 1 1 0 1 0 1
5 4 3 3 0 0 0 0 1 0
5 5 5 1 1 0 1 1 1 0
4 4 4 4 1 0 0 1 0 0
5 5 5 5 1 0 0 0 1 0
3 3 3 3 1 0 0 1 1 0
4 4 4 4 1 0 0 0 1 0
4 2 2 2 1 0 0 0 1 0
4 4 5 4 1 1 1 0 1 0
5 5 5 3 0 0 1 1 0 1
4 3 3 2 1 0 0 0 1 1
5 5 5 2 0 0 0 1 1 0
4 4 3 3 1 0 1 1 0 1
5 4 4 4 1 1 0 0 0 0
4 4 4 4 1 0 0 0 1 0
4 3 3 2 1 1 0 0 0 0
5 3 4 5 1 0 0 0 0 0
;
RUN;

/*--------------------------- H1: Price Sensitivity & Beverage Choice -------------------------*/
/* Hypothesis 1 (H1): Price sensitivity significantly influences the choice of beverage brands
among consumers. */
DATA transformed_data;
    SET numeric_cleaned_data;

    /* Calculate Price Sensitivity Score (Sum of Likert Responses) */
    Price_Sensitivity_Score = S3_item1_Num + S3_item2_Num + S3_item3_Num + S3_item4_Num;

    /* Create a new categorical variable */
    IF S4_trusted_BoostJuice = 1 THEN S4_trusted_Brand = "BoostJuice";
    ELSE IF S4_trusted_Tropicana = 1 THEN S4_trusted_Brand = "Tropicana";
    ELSE IF S4_trusted_Yeos = 1 THEN S4_trusted_Brand = "Yeos";
    ELSE IF S4_trusted_VSoy = 1 THEN S4_trusted_Brand = "VSoy";
    ELSE IF S4_trusted_FarmFresh = 1 THEN S4_trusted_Brand = "FarmFresh";
    ELSE IF S4_trusted_Youmie = 1 THEN S4_trusted_Brand = "Youmie";
    ELSE S4_trusted_Brand = "Others";

RUN;

/* One-Way ANOVA: Price Sensitivity Score vs. Trusted Brand */
PROC ANOVA DATA=transformed_data;
    CLASS S4_trusted_Brand;
    MODEL Price_Sensitivity_Score = S4_trusted_Brand;
    MEANS S4_trusted_Brand / TUKEY; /* Tukey's Post-hoc Test */
RUN;

/* Additional Descriptive Statistics */
PROC MEANS DATA=transformed_data MEAN STD MIN MAX;
    VAR Price_Sensitivity_Score;
    CLASS S4_trusted_Brand;
RUN;
