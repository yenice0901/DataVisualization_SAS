/* numeric_cleaned_data mock: real (already-anonymized, purely numeric) rows
   sampled from this repo's own cleaned_HBP_responses.csv, narrowed to the
   columns the visualization section below reads. */
DATA numeric_cleaned_data;
    INPUT S3_item1_Num S3_item3_Num PriceRange_Num ConsumeFreq_Num
          S4_trusted_BoostJuice;
    DATALINES;
4 4 4 4 1
5 4 3 3 1
5 3 3 3 0
4 5 4 3 1
5 3 3 1 0
5 5 4 3 1
4 4 1 3 1
5 5 4 4 1
3 3 4 1 1
4 4 3 3 1
4 2 3 4 1
4 5 2 3 1
5 5 1 4 0
4 3 4 4 1
5 5 2 4 0
4 3 1 2 1
5 4 2 3 1
4 4 3 1 1
4 3 3 2 1
5 4 4 3 1
;
RUN;

PROC FORMAT;
    /* Switch Brands Decision */
    VALUE BrandSwitchFmt
        1 = "Strongly Disagree"
        2 = "Disagree"
        3 = "Neutral"
        4 = "Agree"
        5 = "Strongly Agree";

    /* Purchase Frequency */
    VALUE ConsumeFreqFmt
        1 = "Rarely"
        2 = "Occasionally"
        3 = "Frequently"
        4 = "Very Frequently";

    /* Preferred Price Range */
    VALUE PriceRangeFmt
        1 = "Low"
        2 = "Medium"
        3 = "High"
        4 = "Premium";
RUN;

/*--------------------------- H1: Price Sensitivity & Beverage Choice -------------------------*/

/* Bar Chart: Price Importance vs. Brand Switching Behavior */
PROC SGPLOT DATA=numeric_cleaned_data;
    VBAR S3_item1_Num / GROUP=S3_item3_Num GROUPDISPLAY=CLUSTER GROUPORDER=DATA;
    FORMAT S3_item3_Num BrandSwitchFmt.; /* Apply format without modifying data */
    XAXIS LABEL="Price Sensitivity Score";
    YAXIS LABEL="Count of Respondents";
    TITLE "Price Importance vs. Decision to Switch Brands Based on Price";
RUN;

/* Stacked Bar Chart: Preferred Price Range vs. Purchase Frequency */
PROC SGPLOT DATA=numeric_cleaned_data;
    VBAR PriceRange_Num / GROUP=ConsumeFreq_Num GROUPDISPLAY=STACK GROUPORDER=DATA;
    FORMAT PriceRange_Num PriceRangeFmt. ConsumeFreq_Num ConsumeFreqFmt.;
    XAXIS LABEL="Preferred Price Range";
    YAXIS LABEL="Count of Respondents";
    TITLE "Preferred Price Range vs. Purchase Frequency";
RUN;

/* Box Plot: Price Sensitivity by Trusted Brand */
PROC SGPLOT DATA=numeric_cleaned_data;
    VBOX S3_item1_Num / CATEGORY=S4_trusted_BoostJuice;
    XAXIS LABEL="Trusted Brand";
    YAXIS LABEL="Price Sensitivity Score";
    TITLE "Price Sensitivity by Trusted Brand";
RUN;
