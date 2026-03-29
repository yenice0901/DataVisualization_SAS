PROC IMPORT DATAFILE="/home/u64152843/HBP_Responses.csv"
    OUT=responses_data
    DBMS=CSV
    REPLACE;
    GUESSINGROWS=MAX;
RUN;

PROC CONTENTS DATA=responses_data;
RUN;

PROC PRINT DATA=responses_data (OBS=5);
RUN;

/*--------------rename variable-------------*/ 
PROC DATASETS LIB=WORK;
    MODIFY responses_data;
    RENAME "Email Address"N = S1_email;
    RENAME "Age"N = S1_age;
    RENAME "Gender"N =S1_gender;
    RENAME "Employment status"N = S1_employmentStatus;
    RENAME "What is one feature you wish mor"N = EOS_featureRequest;
    RENAME "How would you describe your life"N = S1_lifestyle; 
    RENAME "Which type of healthy beverages"N = S2_beveragesType; 
    RENAME "How often do you consume health"N = S2_oftenConsumeHealth;
    RENAME "What is the primary reason you c"N = S2_primaryReason; 
    RENAME "Do you prefer low-calorie bever"N = S5_lowCalorie; 
    RENAME "What is your preferred price ran"N = S3_priceRange;  
    RENAME "If a brand you trust increases"N = S3_priceIncreases;
    RENAME "If a lesser-known brand had bet"N  = S4_lesserknownVSpopular;
    RENAME "Which beverage brand do you trus"N  = S4_brandTrusted;
    RENAME "What improvements would make you"N = AF_improvement;  
    RENAME "What influences your decision to"N  = AF_influencesNewBrand;
    RENAME "Which brand do you prefer the mo"N = BrandPrefer;
    RENAME "Do you actively check calorie co"N = CheckCalorie; 
QUIT;

/*---------------------check missing value------------------*/
PROC MEANS DATA=responses_data NMISS N;
RUN;

DATA cleaned_data;
	/*----------remove whole empty responses column--------------*/
     SET responses_data (DROP=Timestamp S1_email BrandPrefer CheckCalorie);
         /*----------remove rows with missing value--------*/
     IF CMISS(of _ALL_) > 5 THEN DELETE;
     	/*--------to remove missing value "-"/NA in input question-----*/
     IF EOS_featureRequest = "-" OR EOS_featureRequest ="NA" THEN EOS_featureRequest ="No comment";
     	/* ------Select all variables starting with 'S2_features'------- */
    ARRAY s2_vars {*} S2_features:; 
    
    DO i = 1 TO DIM(s2_vars);
        IF MISSING(s2_vars[i]) THEN 
            s2_vars[i] = "haven't tried";
        ELSE 
            s2_vars[i] = s2_vars[i]; /* Keep original value */
    END;
    
    DROP i;
    IF S4_brandTrusted = "None" OR LENGTHN(S4_brandTrusted)=1 THEN S4_brandTrusted = "No preferred brand";
    IF missing(S4_lesserknownVSpopular) then S4_lesserknownVSpopular = "Neutral"; 
RUN;

Data numeric_cleaned_data;
	set cleaned_data;
	/*---------Convert categorical Data to Numeric--------*/
    /* Trim spaces and match correctly */
	S1_age = strip(S1_age);
	
    IF S1_age = "Under 18" THEN S1_age_Num = 1;
    ELSE IF S1_age = "18 - 24" THEN S1_age_Num = 2;
    ELSE IF S1_age = "25 - 40" THEN S1_age_Num = 3;
    ELSE IF S1_age = "41 - 60" THEN S1_age_Num = 4;
    ELSE S1_age_Num = 5;
    
    IF S1_gender = "Male" THEN S1_gender_Num = 1;
    ELSE S1_gender_Num = 2;
    
    IF S1_employmentStatus= "Full-time employment" THEN S1_employmentStatusNum = 1;
    ELSE IF S1_employmentStatus = "Part-time employment" THEN S1_employmentStatusNum  = 2;
    ELSE IF S1_employmentStatus = "Self-employed" THEN S1_employmentStatusNum = 3;
    ELSE IF S1_employmentStatus = "Unemployed" THEN S1_employmentStatusNum = 4;
    ELSE IF S1_employmentStatus = "Student" THEN S1_employmentStatusNum = 5;
    ELSE IF S1_employmentStatus = "Retired" THEN S1_employmentStatusNum = 6;
    ELSE S1_employmentStatusNum = 7;
    
	IF S1_lifestyle = "Health-conscious" THEN S1_lifestyle_Num = 1;
    ELSE IF S1_lifestyle = "Moderately health-conscious (I try to make healthier choices occasionally)" THEN S1_lifestyle_Num = 2;
    ELSE IF S1_lifestyle = "Not health-conscious" THEN S1_lifestyle_Num = 3;
    
    /* Convert S2_oftenConsumeHealth to numeric */
    IF S2_oftenConsumeHealth = "Rarely" THEN ConsumeFreq_Num = 1;
    ELSE IF S2_oftenConsumeHealth = "Once a month" THEN ConsumeFreq_Num = 2;
    ELSE IF S2_oftenConsumeHealth = "Once a week" THEN ConsumeFreq_Num = 3;
    ELSE IF S2_oftenConsumeHealth = "2 - 3 times a week" THEN ConsumeFreq_Num = 4;
    ELSE IF S2_oftenConsumeHealth = "Daily" THEN ConsumeFreq_Num = 5;

    /* Convert S3_priceRange to numeric */
    IF S3_priceRange = "Below RM 3.00 (per serving)" THEN PriceRange_Num = 1;
    ELSE IF S3_priceRange = "RM 3.00 - 5.90 (per serving)" THEN PriceRange_Num = 2;
    ELSE IF S3_priceRange = "RM 6.00 - 7.90 (per serving)" THEN PriceRange_Num = 3;
    ELSE IF S3_priceRange = "RM 8.00 - 10.00 (per serving)" THEN PriceRange_Num = 4;
    ELSE IF S3_priceRange = "Above RM 10.00 (per serving)" THEN PriceRange_Num = 5;
    
    /*--------S3_item------*/
    IF S3_item1 = "1 (Strongly Disagree)" THEN S3_item1_Num  = 1;
    ELSE IF S3_item1 = "2 (Disagree)" THEN S3_item1_Num = 2;
    ELSE IF S3_item1 = "3 (Neutral)" THEN S3_item1_Num = 3;
    ELSE IF S3_item1 = "4 (Agree)" THEN S3_item1_Num = 4;
    ELSE IF S3_item1 = "5 (Strongly Agree)" THEN S3_item1_Num = 5;
    
    IF S3_item2 = "1 (Strongly Disagree)" THEN S3_item2_Num  = 1;
    ELSE IF S3_item2 = "2 (Disagree)" THEN S3_item2_Num = 2;
    ELSE IF S3_item2 = "3 (Neutral)" THEN S3_item2_Num = 3;
    ELSE IF S3_item2 = "4 (Agree)" THEN S3_item2_Num = 4;
    ELSE IF S3_item2 = "5 (Strongly Agree)" THEN S3_item2_Num = 5;
    
    IF S3_item3 = "1 (Strongly Disagree)" THEN S3_item3_Num  = 1;
    ELSE IF S3_item3 = "2 (Disagree)" THEN S3_item3_Num = 2;
    ELSE IF S3_item3 = "3 (Neutral)" THEN S3_item3_Num = 3;
    ELSE IF S3_item3 = "4 (Agree)" THEN S3_item3_Num = 4;
    ELSE IF S3_item3 = "5 (Strongly Agree)" THEN S3_item3_Num = 5;
    
    IF S3_item4 = "1 (Strongly Disagree)" THEN S3_item4_Num  = 1;
    ELSE IF S3_item4 = "2 (Disagree)" THEN S3_item4_Num = 2;
    ELSE IF S3_item4 = "3 (Neutral)" THEN S3_item4_Num = 3;
    ELSE IF S3_item4 = "4 (Agree)" THEN S3_item4_Num = 4;
    ELSE IF S3_item4 = "5 (Strongly Agree)" THEN S3_item4_Num = 5;

	/*------------S3_priceIncrease-----------*/
	IF S3_priceIncreases = "Yes, without hesitation" THEN S3_priceIncreases = "Yes";
    ELSE IF S3_priceIncreases = "Yes, but would consider alternatives" THEN S3_priceIncreases = "Maybe";
    ELSE IF S3_priceIncreases = "No, I would switch to a cheaper alternative" THEN S3_priceIncreases = "No";

	/*------------S4_item--------------------*/
	IF S4_item1 = "1 (Strongly Disagree)" THEN S4_item1_Num  = 1;
    ELSE IF S4_item1 = "2 (Disagree)" THEN S4_item1_Num = 2;
    ELSE IF S4_item1 = "3 (Neutral)" THEN S4_item1_Num = 3;
    ELSE IF S4_item1 = "4 (Agree)" THEN S4_item1_Num = 4;
    ELSE IF S4_item1 = "5 (Strongly Agree)" THEN S4_item1_Num = 5;
    
    IF S4_item2 = "1 (Strongly Disagree)" THEN S4_item2_Num  = 1;
    ELSE IF S4_item2 = "2 (Disagree)" THEN S4_item2_Num = 2;
    ELSE IF S4_item2 = "3 (Neutral)" THEN S4_item2_Num = 3;
    ELSE IF S4_item2 = "4 (Agree)" THEN S4_item2_Num = 4;
    ELSE IF S4_item2 = "5 (Strongly Agree)" THEN S4_item2_Num = 5;
    
    IF S4_item3 = "1 (Strongly Disagree)" THEN S4_item3_Num  = 1;
    ELSE IF S4_item3 = "2 (Disagree)" THEN S4_item3_Num = 2;
    ELSE IF S4_item3 = "3 (Neutral)" THEN S4_item3_Num = 3;
    ELSE IF S4_item3 = "4 (Agree)" THEN S4_item3_Num = 4;
    ELSE IF S4_item3 = "5 (Strongly Agree)" THEN S4_item3_Num = 5;
    
    IF S4_item4 = "1 (Strongly Disagree)" THEN S4_item4_Num  = 1;
    ELSE IF S4_item4 = "2 (Disagree)" THEN S4_item4_Num = 2;
    ELSE IF S4_item4 = "3 (Neutral)" THEN S4_item4_Num = 3;
    ELSE IF S4_item4 = "4 (Agree)" THEN S4_item4_Num = 4;
    ELSE IF S4_item4 = "5 (Strongly Agree)" THEN S4_item4_Num = 5;
    
    IF S4_item5 = "1 (Strongly Disagree)" THEN S4_item5_Num  = 1;
    ELSE IF S4_item5 = "2 (Disagree)" THEN S4_item5_Num = 2;
    ELSE IF S4_item5 = "3 (Neutral)" THEN S4_item5_Num = 3;
    ELSE IF S4_item5 = "4 (Agree)" THEN S4_item5_Num = 4;
    ELSE IF S4_item5 = "5 (Strongly Agree)" THEN S4_item5_Num = 5;

    /*---------S4_rank----------------*/
    /* S4_rank_Health benefits */
    IF S4_rank_HealthBenefits = "1st" THEN S4_rank_HealthBenefits_Num  = 1;
    ELSE IF S4_rank_HealthBenefits = "2nd" THEN S4_rank_HealthBenefits_Num = 2;
    ELSE IF S4_rank_HealthBenefits = "3rd" THEN S4_rank_HealthBenefits_Num = 3;
    ELSE IF S4_rank_HealthBenefits= "4th" THEN S4_rank_HealthBenefits_Num = 4;
    ELSE IF S4_rank_HealthBenefits = "5th" THEN S4_rank_HealthBenefits_Num = 5;
    
    /* S4_rank_Brand reputation */
    IF S4_rank_BrandReputation = "1st" THEN S4_rank_BrandReputation_Num  = 1;
    ELSE IF S4_rank_BrandReputation = "2nd" THEN S4_rank_BrandReputation_Num = 2;
    ELSE IF S4_rank_BrandReputation = "3rd" THEN S4_rank_BrandReputation_Num = 3;
    ELSE IF S4_rank_BrandReputation = "4th" THEN S4_rank_BrandReputation_Num = 4;
    ELSE IF S4_rank_BrandReputation = "5th" THEN S4_rank_BrandReputation_Num = 5;
    
    /* S4_rank_Price */
    IF S4_rank_Price = "1st" THEN S4_rank_Price_Num  = 1;
    ELSE IF S4_rank_Price = "2nd" THEN S4_rank_Price_Num = 2;
    ELSE IF S4_rank_Price = "3rd" THEN S4_rank_Price_Num = 3;
    ELSE IF S4_rank_Price = "4th" THEN S4_rank_Price_Num = 4;
    ELSE IF S4_rank_Price = "5th" THEN S4_rank_Price_Num = 5;
    
    /* S4_rank_Product taste */
    IF S4_rank_ProductTaste = "1st" THEN S4_rank_ProductTaste_Num  = 1;
    ELSE IF S4_rank_ProductTaste = "2nd" THEN S4_rank_ProductTaste_Num = 2;
    ELSE IF S4_rank_ProductTaste = "3rd" THEN S4_rank_ProductTaste_Num = 3;
    ELSE IF S4_rank_ProductTaste = "4th" THEN S4_rank_ProductTaste_Num = 4;
    ELSE IF S4_rank_ProductTaste = "5th" THEN S4_rank_ProductTaste_Num = 5;
    
    /* S4_rank_Packaging */
    IF S4_rank_Packaging = "1st" THEN S4_rank_Packaging_Num  = 1;
    ELSE IF S4_rank_Packaging = "2nd" THEN S4_rank_Packaging_Num = 2;
    ELSE IF S4_rank_Packaging = "3rd" THEN S4_rank_Packaging_Num = 3;
    ELSE IF S4_rank_Packaging = "4th" THEN S4_rank_Packaging_Num = 4;
    ELSE IF S4_rank_Packaging = "5th" THEN S4_rank_Packaging_Num = 5;
    
    /*-------------S4_lesserknownVSpopular-------------*/
    IF S4_lesserknownVSpopular = "Yes" THEN S4_lesserknownVSpopular_Num =1;
    ELSE IF S4_lesserknownVSpopular = "No" THEN S4_lesserknownVSpopular_Num =2;
    ELSE IF S4_lesserknownVSpopular = "Maybe" THEN S4_lesserknownVSpopular_Num =3;
    ELSE S4_lesserknownVSpopular = 4;
    
    /*---------------S5_item----------------*/
   IF S5_item1 = "1 (Strongly Disagree)" THEN S5_item1_Num  = 1;
    ELSE IF S5_item1 = "2 (Disagree)" THEN S5_item1_Num = 2;
    ELSE IF S5_item1 = "3 (Neutral)" THEN S5_item1_Num = 3;
    ELSE IF S5_item1 = "4 (Agree)" THEN S5_item1_Num = 4;
    ELSE IF S5_item1 = "5 (Strongly Agree)" THEN S5_item1_Num = 5;
    
    IF S5_item2 = "1 (Strongly Disagree)" THEN S5_item2_Num  = 1;
    ELSE IF S5_item2 = "2 (Disagree)" THEN S5_item2_Num = 2;
    ELSE IF S5_item2 = "3 (Neutral)" THEN S5_item2_Num = 3;
    ELSE IF S5_item2 = "4 (Agree)" THEN S5_item2_Num = 4;
    ELSE IF S5_item2 = "5 (Strongly Agree)" THEN S5_item2_Num = 5;
    
    IF S5_item3 = "1 (Strongly Disagree)" THEN S5_item3_Num  = 1;
    ELSE IF S5_item3 = "2 (Disagree)" THEN S5_item3_Num = 2;
    ELSE IF S5_item3 = "3 (Neutral)" THEN S5_item3_Num = 3;
    ELSE IF S5_item3 = "4 (Agree)" THEN S5_item3_Num = 4;
    ELSE IF S5_item3 = "5 (Strongly Agree)" THEN S5_item3_Num = 5;
    
    IF S5_item4 = "1 (Strongly Disagree)" THEN S5_item4_Num  = 1;
    ELSE IF S5_item4 = "2 (Disagree)" THEN S5_item4_Num = 2;
    ELSE IF S5_item4 = "3 (Neutral)" THEN S5_item4_Num = 3;
    ELSE IF S5_item4 = "4 (Agree)" THEN S5_item4_Num = 4;
    ELSE IF S5_item4 = "5 (Strongly Agree)" THEN S5_item4_Num = 5;
    
    /*-----------S5_lowCalorie----------*/
   IF S5_lowCalorie = "Yes, I prefer low-calorie beverages and always check calorie content." THEN S5_lowCalorie_Num = 1;
    ELSE IF S5_lowCalorie = "Yes, I prefer low-calorie beverages but only check calorie content sometimes." THEN S5_lowCalorie_Num = 2;
    ELSE IF S5_lowCalorie = "No, I do not prefer low-calorie beverages, but I check calorie content." THEN S5_lowCalorie_Num = 3;
    ELSE IF S5_lowCalorie = "No, I do not prefer low-calorie beverages and do not check calorie content." THEN S5_lowCalorie_Num = 4;
    ELSE IF S5_lowCalorie = "I have no preference for low-calorie beverages and do not check calorie content." THEN S5_lowCalorie_Num = 5;
  

/*---------------------------multiple choice-------------------------*/
    /*----------S2_beveragesType---------*/
    Juices = (FIND(S2_beveragesType, "Juices", "i") > 0);
    SoyMilk = (FIND(S2_beveragesType, "Soy Milk", "i") > 0);
    YogurtDrink = (FIND(S2_beveragesType, "Yogurt Drink", "i") > 0);
    GreenTea = (FIND(S2_beveragesType, "Green Tea", "i") > 0);
    Kombucha = (FIND(S2_beveragesType, "Kombucha", "i") > 0);
    Other = (FIND(S2_beveragesType, "Other", "i") > 0);
    
    /*--------S2_primaryReason-----------*/
    Brand_Reputation = (FIND(S2_primaryReason, "Brand reputation", 'i') > 0);
    Convenience = (FIND(S2_primaryReason, "Convenience", 'i') > 0);
    Health_Benefits = (FIND(S2_primaryReason, "Health benefits", 'i') > 0);
    Low_Calorie = (FIND(S2_primaryReason, "Low-calorie options", 'i') > 0);
    Taste_Flavor = (FIND(S2_primaryReason, "Taste / Flavor", 'i') > 0);
    
    /*-------S2_features_brand-----------*/
   /* Boost Juice */
    Boost_Natural = (FIND(S2_features_BoostJuice, "Natural ingredients", 'i') > 0);
    Boost_LowCal = (FIND(S2_features_BoostJuice, "Low-calorie option", 'i') > 0);
    Boost_Nutrition = (FIND(S2_features_BoostJuice, "High nutritional value", 'i') > 0);
    Boost_Affordable = (FIND(S2_features_BoostJuice, "Affordable price", 'i') > 0);
    Boost_Brand = (FIND(S2_features_BoostJuice, "Brand reputation", 'i') > 0);

    /* Tropicana */
    Tropicana_Natural = (FIND(S2_features_Tropicana, "Natural ingredients", 'i') > 0);
    Tropicana_LowCal = (FIND(S2_features_Tropicana, "Low-calorie option", 'i') > 0);
    Tropicana_Nutrition = (FIND(S2_features_Tropicana, "High nutritional value", 'i') > 0);
    Tropicana_Affordable = (FIND(S2_features_Tropicana, "Affordable price", 'i') > 0);
    Tropicana_Brand = (FIND(S2_features_Tropicana, "Brand reputation", 'i') > 0);

    /* Yeo's */
    Yeo_Natural = (FIND(S2_features_Yeos, "Natural ingredients", 'i') > 0);
    Yeo_LowCal = (FIND(S2_features_Yeos, "Low-calorie option", 'i') > 0);
    Yeo_Nutrition = (FIND(S2_features_Yeos, "High nutritional value", 'i') > 0);
    Yeo_Affordable = (FIND(S2_features_Yeos, "Affordable price", 'i') > 0);
    Yeo_Brand = (FIND(S2_features_Yeos, "Brand reputation", 'i') > 0);

    /* V-Soy */
    VSoy_Natural = (FIND(S2_features_VSoy, "Natural ingredients", 'i') > 0);
    VSoy_LowCal = (FIND(S2_features_VSoy, "Low-calorie option", 'i') > 0);
    VSoy_Nutrition = (FIND(S2_features_VSoy, "High nutritional value", 'i') > 0);
    VSoy_Affordable = (FIND(S2_features_VSoy, "Affordable price", 'i') > 0);
    VSoy_Brand = (FIND(S2_features_VSoy, "Brand reputation", 'i') > 0);

    /* Farm Fresh Yogurt */
    FarmFresh_Natural = (FIND(S2_features_FarmFreshYogurt, "Natural ingredients", 'i') > 0);
    FarmFresh_LowCal = (FIND(S2_features_FarmFreshYogurt, "Low-calorie option", 'i') > 0);
    FarmFresh_Nutrition = (FIND(S2_features_FarmFreshYogurt, "High nutritional value", 'i') > 0);
    FarmFresh_Affordable = (FIND(S2_features_FarmFreshYogurt, "Affordable price", 'i') > 0);
    FarmFresh_Brand = (FIND(S2_features_FarmFreshYogurt, "Brand reputation", 'i') > 0);

    /* Youmie Rice Yogurt */
    Youmie_Natural = (FIND(S2_features_YoumieRiceYogurt, "Natural ingredients", 'i') > 0);
    Youmie_LowCal = (FIND(S2_features_YoumieRiceYogurt, "Low-calorie option", 'i') > 0);
    Youmie_Nutrition = (FIND(S2_features_YoumieRiceYogurt, "High nutritional value", 'i') > 0);
    Youmie_Affordable = (FIND(S2_features_YoumieRiceYogurt, "Affordable price", 'i') > 0);
    Youmie_Brand = (FIND(S2_features_YoumieRiceYogurt, "Brand reputation", 'i') > 0);
    
    /*----------S4_brandTrusted---------*/
    S4_trusted_BoostJuice  = (FIND(S4_brandTrusted, "Boost Juice", "i") > 0);
    S4_trusted_Tropicana   = (FIND(S4_brandTrusted, "Tropicana", "i") > 0);
    S4_trusted_Yeos        = (FIND(S4_brandTrusted, "Yeo's", "i") > 0);
    S4_trusted_VSoy        = (FIND(S4_brandTrusted, "V-Soy", "i") > 0);
    S4_trusted_FarmFresh   = (FIND(S4_brandTrusted, "Farm Fresh", "i") > 0);
    S4_trusted_Youmie      = (FIND(S4_brandTrusted, "Youmie Rice Yogurt", "i") > 0);
    S4_trusted_Others      = (FIND(S4_brandTrusted, "Others", "i") > 0);
    
    /*----------------AF_inprovement-------------*/
    AF_improvement_BrandRep = (FIND(AF_improvement, "Stronger brand reputation", 'i') > 0);
    AF_improvement_Pricing = (FIND(AF_improvement, "Better pricing", 'i') > 0);
    AF_improvement_Flavor = (FIND(AF_improvement, "More flavor options / better taste", 'i') > 0);
    AF_improvement_Health = (FIND(AF_improvement, "Enhanced health benefits / healthier ingredients", 'i') > 0);
    AF_improvement_Packaging = (FIND(AF_improvement, "Improved packaging", 'i') > 0);
     AF_improvement_Other = (FIND(AF_improvement, "Other:", 'i') > 0);
     
   /*---------------AF_influencesNewBrand----------*/
    AF_influences_Recommendations = (FIND(AF_influencesNewBrand, "Recommendations from others", 'i') > 0);
    AF_influences_Ads = (FIND(AF_influencesNewBrand, "Advertisements", 'i') > 0);
    AF_influences_Promotions = (FIND(AF_influencesNewBrand, "Promotions / Discounts", 'i') > 0);
    AF_influences_Curiosity = (FIND(AF_influencesNewBrand, "Curiosity", 'i') > 0);
    AF_influences_BrandRep = (FIND(AF_influencesNewBrand, "Brand reputation", 'i') > 0);
    AF_influences_Other = (FIND(AF_influencesNewBrand, "Other:", 'i') > 0);
    
      /* Drop original character variables */
    DROP S1_age S1_gender S1_employmentStatus S1_lifestyle S2_beveragesType S2_oftenConsumeHealth S2_primaryReason 
    S3_priceRange S3_item1 S3_item2 S3_item3 S3_item4 S3_priceIncreases
    S5_lowCalorie S4_item1 S4_item2	S4_item3 S4_item4 S4_item5 S4_rank_HealthBenefits S4_rank_BrandReputation S4_rank_Price	S4_rank_ProductTaste S4_rank_Packaging	
    S4_lesserknownVSpopular	S4_brandTrusted	S5_item1 S5_item2 S5_item3 S5_item4	
    AF_improvement AF_influencesNewBrand EOS_featureRequest	
    S2_features_BoostJuice	S2_features_Tropicana S2_features_Yeos	S2_features_VSoy S2_features_FarmFreshYogurt S2_features_YoumieRiceYogurt;
RUN;
  
/*-------------------check data after cleaned----------------------------*/
PROC PRINT DATA=numeric_cleaned_data;
RUN;


PROC EXPORT DATA=numeric_cleaned_data
    OUTFILE="/home/u64152843/cleaned_HBP_responses.csv"
    DBMS=CSV
    REPLACE;
    PUTNAMES=YES;
RUN;


PROC CONTENTS DATA=numeric_cleaned_data;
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
    TABLES (S4_trusted_BoostJuice S4_trusted_FarmFresh S4_trusted_Tropicana 
            S4_trusted_VSoy S4_trusted_Yeos S4_trusted_Youmie) * 
           (S4_rank_BrandReputation_Num S4_rank_ProductTaste_Num S4_rank_Packaging_Num) / CHISQ;
RUN;

PROC FREQ DATA=numeric_cleaned_data;
    TABLES S4_rank_BrandReputation_Num S4_rank_ProductTaste_Num S4_rank_Packaging_Num;
RUN;

/* Hypothesis 3 (H3): Female consumers are more likely to prefer low-calorie beverage options compared to male consumers. */
PROC FREQ DATA=numeric_cleaned_data;
    TABLES S1_gender_Num * S5_lowCalorie_Num / CHISQ;
RUN;

/*--------------------------- Data Visualization -------------------------*/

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

    /* Brand Reputation Importance */
    VALUE BrandReputationFmt
        1 = "Not Important"
        2 = "Slightly Important"
        3 = "Neutral"
        4 = "Important"
        5 = "Very Important";

    /* Would Buy Despite Price Increase */
    VALUE BuyDespitePriceFmt
        1 = "No"
        2 = "Maybe"
        3 = "Yes";

    /* Gender */
    VALUE GenderFmt
        1 = "Male"
        2 = "Female";

    /* Preference for Low-Calorie Beverages */
    VALUE LowCalPrefFmt
        1 = "Not Preferred"
        2 = "Slightly Preferred"
        3 = "Moderately Preferred"
        4 = "Highly Preferred"
        5 = "Strongly Preferred";

    /* Checking Calorie Content */
    VALUE CheckCalorieFmt
        1 = "Never Check"
        2 = "Sometimes Check"
        3 = "Always Check";

    /* Willingness to Pay More for Low-Calorie */
    VALUE PayMoreFmt
        1 = "Not Willing"
        2 = "Slightly Willing"
        3 = "Moderately Willing"
        4 = "Highly Willing"
        5 = "Very Willing";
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

/*--------------------------- H2: Brand Reputation & Purchase Decision -------------------------*/

/* Heatmap: Correlation Between Brand Reputation, Price, and Taste Influence */
PROC CORR DATA=numeric_cleaned_data NOPRINT PLOTS=MATRIX(HISTOGRAM);
    VAR S4_item1_Num S4_item3_Num S4_item4_Num S4_item5_Num;
    TITLE "Correlation Between Brand Reputation, Price, and Taste Influence";
RUN;

/* Bar Chart: Brand Reputation vs. Purchase Decision */
PROC SGPLOT DATA=numeric_cleaned_data;
    VBAR S4_item1_Num / GROUP=S3_item4_Num GROUPDISPLAY=CLUSTER GROUPORDER=DATA;
    FORMAT S4_item1_Num BrandReputationFmt. S3_item4_Num BuyDespitePriceFmt.;
    XAXIS LABEL="Brand Reputation Importance Score";
    YAXIS LABEL="Count of Respondents";
    TITLE "Brand Reputation vs. Purchase Decision";
RUN;

/* Stacked Bar Chart: Importance Rankings of Brand, Price, Taste, Packaging */
PROC TRANSPOSE DATA=numeric_cleaned_data OUT=long_data(rename=(COL1=Ranking_Score)) NAME=Ranking_Type;
    VAR S4_rank_HealthBenefits_Num S4_rank_BrandReputation_Num S4_rank_Price_Num S4_rank_ProductTaste_Num S4_rank_Packaging_Num;
RUN;

PROC SGPLOT DATA=long_data;
    HBAR Ranking_Score / GROUP=Ranking_Type GROUPDISPLAY=STACK;
    XAXIS LABEL="Count of Respondents";
    YAXIS LABEL="Ranking Positions (1st to 5th)";
    TITLE "Stacked Bar Chart: Importance Rankings of Health Benefits, Brand, Price, Taste, and Packaging"; 
RUN;

/*--------------------------- H3: Gender & Low-Calorie Preference -------------------------*/

/* Grouped Bar Chart: Gender vs. Preference for Low-Calorie Beverages */
PROC SGPLOT DATA=numeric_cleaned_data;
    VBAR S1_gender_Num / RESPONSE=S5_item1_Num STAT=MEAN;
    FORMAT S1_gender_Num GenderFmt. S5_item1_Num LowCalPrefFmt.;
    XAXIS LABEL="Gender";
    YAXIS LABEL="Average Preference Score for Low-Calorie Beverages";
    TITLE "Gender vs. Preference for Low-Calorie Beverages";
RUN;

/* Pie Chart: Percentage of Consumers Who Actively Check Calorie Content */
PROC GCHART DATA=numeric_cleaned_data;
    PIE S5_lowCalorie_Num / DISCRETE PERCENT=INSIDE SLICE=OUTSIDE;
    FORMAT S5_lowCalorie_Num CheckCalorieFmt.;
    TITLE "Percentage of Consumers Who Actively Check Calorie Content";
RUN;

/* Stacked Bar Chart: Gender vs. Willingness to Pay More for Low-Calorie Beverages */
PROC SGPLOT DATA=numeric_cleaned_data;
    VBAR S1_gender_Num / GROUP=S5_item3_Num GROUPDISPLAY=STACK GROUPORDER=DATA;
    FORMAT S1_gender_Num GenderFmt. S5_item3_Num PayMoreFmt.;
    XAXIS LABEL="Gender";
    YAXIS LABEL="Count of Respondents";
    TITLE "Gender vs. Willingness to Pay More for Low-Calorie Beverages";
RUN;


/*--------------------------- Hypothesis Testing -------------------------*/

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

/* Chi-Square Test of Independence */
PROC FREQ DATA=transformed_data;
    TABLES PriceRange_Num * S4_trusted_Brand / CHISQ;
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


/*--------------------------- H2: Brand Reputation & Purchase Decision -------------------------*/
/* Hypothesis 2 (H2): Brand reputation has a stronger influence on customer purchasing decisions compared to 
product taste or packaging. */

DATA transformed_data2;
    SET numeric_cleaned_data;
    
    purchasing_decision = MEAN(S4_item1_Num, S4_item2_Num, S4_item3_Num, S4_item4_Num, S4_item5_Num);

RUN;

/* Multiple Regression Testing which factor (Brand Reputation, Taste, or Packaging) has the 
strongest impact on Purchasing Decision*/
PROC REG DATA=transformed_data2;
    MODEL purchasing_decision = S4_item1_Num S4_item4_Num S4_item5_Num;
RUN;


/* Paired Sample t-Tests */
PROC TTEST DATA=numeric_cleaned_data;
    PAIRED S4_rank_BrandReputation_Num * S4_rank_ProductTaste_Num;
RUN;

PROC TTEST DATA=numeric_cleaned_data;
    PAIRED S4_rank_BrandReputation_Num * S4_rank_Packaging_Num;
RUN;

/*--------------------------- H3: Gender & Low-Calorie Preference -------------------------*/
/* Hypothesis 3 (H3): Female consumers are more likely to prefer low-calorie beverage 
options compared to male consumers. */
DATA transformed_data3;
    SET numeric_cleaned_data;
    
    /* Questionaire Section 5 Do you prefer ... */
    IF S5_lowCalorie_Num IN (3, 4, 5) THEN S5_lowCalorie_Binary = 0; /* No preference */
    ELSE IF S5_lowCalorie_Num IN (1, 2) THEN S5_lowCalorie_Binary = 1; /* Prefers low-calorie */
   
   /* Create a new variable: Total Likert Score */
  LowCal_LikertScore = SUM(S5_item1_Num, S5_item2_Num, S5_item3_Num, S5_item4_Num);
RUN;

/* Define formats to label gender and preference categories */
PROC FORMAT;
    VALUE gender_fmt 1 = 'Male' 2 = 'Female';
    VALUE pref_fmt 0 = 'Does Not Prefer' 1 = 'Prefers';
RUN;

/* Chi-Square Test of Independence  */
PROC FREQ DATA=transformed_data3;
    TABLES S1_gender_Num * S5_lowCalorie_Binary / CHISQ;
    FORMAT S1_gender_Num gender_fmt. S5_lowCalorie_Binary pref_fmt.;
RUN;


/* Independent t-Test */
PROC TTEST DATA=transformed_data3;
    CLASS S1_gender_Num;
    VAR LowCal_LikertScore;
    FORMAT S1_gender_Num gender_fmt.;
RUN;

/*--------------------------- Additional Hypothesis -------------------------*/
/* The proportion of respondents aged 18-24 consuming healthy/functional beverages 
is higher than other age groups. */

DATA transformed_data4;
    SET numeric_cleaned_data;

    /* Create a binary variable for age group (1 if 18-24, 0 otherwise) */
    Age_18_24 = (S1_age_Num = 2); 

    /* Create a formatted variable for Consumption Frequency */
    LENGTH ConsumeFreq_Formatted $30;
    
    IF ConsumeFreq_Num = 4 THEN ConsumeFreq_Formatted = "5 - Daily";
    ELSE IF ConsumeFreq_Num = 3 THEN ConsumeFreq_Formatted = "4 - Several times a week";
    ELSE IF ConsumeFreq_Num = 2 THEN ConsumeFreq_Formatted = "3 - Weekly";
    ELSE IF ConsumeFreq_Num = 1 THEN ConsumeFreq_Formatted = "2 - Monthly";
    ELSE IF ConsumeFreq_Num = 0 THEN ConsumeFreq_Formatted = "1 - Rarely";
RUN;

PROC FREQ DATA=transformed_data4;
    TABLES Age_18_24 * ConsumeFreq_Formatted / CHISQ;
    TITLE "Chi-Square Test: 18-24 Age Group vs. Beverage Consumption Frequency";
RUN;


