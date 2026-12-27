# Log food and review calories and macronutrients

Add foods to your Diary, choose the amount and meal, and check how the logged calories and macros compare with your daily targets.

## Add a food

1. In **Diary**, tap the floating **+** button and choose **Food** (or tap **+** inside any meal card). If you are adding food within a meal section, that meal is preselected.
2. Open **Catalog** for suggestions based on your diary, or search by name. Expand **Custom Foods** at the top to browse your own entries. Tap a matching base-food category in the search results to filter the list. Tap it again to remove the filter. You can also use **Favorites** or the barcode scanner. See [food catalog settings](food_catalogs.md) to install or update a catalog.
3. Select the food and check the amount. Train Libre suggests your last portion for that product when available. Choose a portion, adjust it with **−** or **+**, or type an amount in grams or milliliters. Choose **Breakfast**, **Lunch**, **Dinner**, or **Snack** and check the date and time.
4. Check the preview of calories, protein, carbohydrates and fat as you adjust the amount. Tap **Add** with the calorie total to save the entry to the selected meal.

The app calculates logged nutrition from the selected food’s database values and the quantity you enter. Catalog values are commonly given per 100 g, so check the food and portion before saving. For a liquid, the amount is in milliliters; the **Add to water intake** option can also record its volume, with sugar and caffeine fields when applicable.

## Use suggestions from your diary

With the search field empty, **Catalog** shows foods you usually log around this time. If you only log coffee in the morning, it stays out of late-night suggestions. Foods logged near midnight can appear on either side of midnight. Meal type, weekday, frequency and common combinations also influence the order.

Clear your search to return to suggestions. If there are no matches for this time, you can browse available food categories. Search and **Favorites** stay available at any hour.

If you often log oats with yogurt, adding oats may bring up **Often paired with** and a suggestion for yogurt. Tap **View** to check the second portion, then tap **Add** to save it to the same meal. You can also ignore the suggestion. Nothing else is added automatically.

## Log macros without a catalog food

1. Open food search and tap **Macros**. Enter a name if useful.
2. Enter exactly three of calories, protein, carbohydrates, and fat; the app calculates the fourth using 4/4/9 kcal per gram. Check that the result is valid.
3. Leave **Amount** blank to enter values for the whole item. If you enter an amount, enter nutrients per 100 g, or per 100 ml for a drink. Optionally add sugar, fiber, salt, or caffeine. To also count the item as a drink, select **Also log as a drink** and enter an amount in ml.
4. Check the date and meal and save. The entry contributes to Diary totals without creating a catalog food or favorite. Open it in the Diary to review or edit it; a linked drink and macro entry are connected when deleted.

## Create a custom food

If you cannot find an item, open **Catalog** and tap **Create Food**. Enter its name and nutrient values, then save it. Nutrient fields are recorded per 100 g; use the package label to enter comparable values. You can also use the calorie calculation control to derive calories from protein, carbohydrates, and fat. Custom food values affect new logs; editing the custom food does not change historical logs.

## Read your daily totals

The **At a Glance** summary cards in **Diary** (labeled **AUF EINEN BLICK** in the German UI) show progress bars for **Calories**, **Protein**, **Carbs**, and **Fat** against your daily targets. It also shows water and an optional extra nutrient (fiber, sugar, or salt, configurable in Settings). These totals summarize the selected day. Calories and macros are calculated from foods logged for that day; a missing item or incorrect quantity changes the totals.

Targets are managed separately from food entries. To understand how Train Libre derives calorie and macro recommendations, see [Bayesian TDEE Estimator](../features/bayesian_tdee_estimator.md) and [Macronutrient Distribution](../features/macro_distribution.md). Recommendations do not automatically replace your active targets. For capture options such as meal photos, voice, and barcode behavior, see [Meal Capture Pipeline](../features/meal_capture_pipeline.md).
