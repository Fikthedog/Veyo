// Local override mapping for additive details (custom ratings/descriptions).
// Keys support multiple formats: 'en:e330', 'e330', 'E330', 'en_e330' etc.
const Map<String, Map<String, dynamic>> additiveOverrides = {
  // E330 - Citric acid (all key variants)
  "en:e330": {
    "name": "Citric acid",
    "description": "A natural acid used as a preservative and flavoring in foods and drinks.",
    "risks": "Generally safe; may cause mild stomach upset in sensitive individuals.",
    "rating": 2
  },
  "e330": {
    "name": "Citric acid",
    "description": "A natural acid used as a preservative and flavoring in foods and drinks.",
    "risks": "Generally safe; may cause mild stomach upset in sensitive individuals.",
    "rating": 2
  },
  "e_330": {
    "name": "Citric acid",
    "description": "A natural acid used as a preservative and flavoring in foods and drinks.",
    "risks": "Generally safe; may cause mild stomach upset in sensitive individuals.",
    "rating": 2
  },

  // E322 - Lecithins
  "en:e322": {
    "name": "Lecithins",
    "description": "Fatty substances used as emulsifiers in foods, often from soy or egg.",
    "risks": "May trigger allergies in people sensitive to soy or eggs.",
    "rating": 3
  },
  "e322": {
    "name": "Lecithins",
    "description": "Fatty substances used as emulsifiers in foods, often from soy or egg.",
    "risks": "May trigger allergies in people sensitive to soy or eggs.",
    "rating": 3
  },
  "e_322": {
    "name": "Lecithins",
    "description": "Fatty substances used as emulsifiers in foods, often from soy or egg.",
    "risks": "May trigger allergies in people sensitive to soy or eggs.",
    "rating": 3
  },

  // E322i - Lecithin
  "en:e322i": {
    "name": "Lecithin",
    "description": "A single type of lecithin used as an emulsifier.",
    "risks": "Allergy risk for soy or egg-sensitive individuals.",
    "rating": 3
  },
  "e322i": {
    "name": "Lecithin",
    "description": "A single type of lecithin used as an emulsifier.",
    "risks": "Allergy risk for soy or egg-sensitive individuals.",
    "rating": 3
  },
  "e_322i": {
    "name": "Lecithin",
    "description": "A single type of lecithin used as an emulsifier.",
    "risks": "Allergy risk for soy or egg-sensitive individuals.",
    "rating": 3
  },

  // E500 - Sodium carbonates
  "en:e500": {
    "name": "Sodium carbonates",
    "description": "Used as raising agents, acidity regulators, or anti-caking agents.",
    "risks": "High intake may affect sodium-sensitive individuals.",
    "rating": 3
  },
  "e500": {
    "name": "Sodium carbonates",
    "description": "Used as raising agents, acidity regulators, or anti-caking agents.",
    "risks": "High intake may affect sodium-sensitive individuals.",
    "rating": 3
  },
  "e_500": {
    "name": "Sodium carbonates",
    "description": "Used as raising agents, acidity regulators, or anti-caking agents.",
    "risks": "High intake may affect sodium-sensitive individuals.",
    "rating": 3
  },

  // E415 - Xanthan gum
  "en:e415": {
    "name": "Xanthan gum",
    "description": "A thickening and stabilizing agent derived from bacterial fermentation.",
    "risks": "May cause mild digestive issues if consumed in large amounts.",
    "rating": 2
  },
  "e415": {
    "name": "Xanthan gum",
    "description": "A thickening and stabilizing agent derived from bacterial fermentation.",
    "risks": "May cause mild digestive issues if consumed in large amounts.",
    "rating": 2
  },
  "e_415": {
    "name": "Xanthan gum",
    "description": "A thickening and stabilizing agent derived from bacterial fermentation.",
    "risks": "May cause mild digestive issues if consumed in large amounts.",
    "rating": 2
  },

  // E471 - Mono- and diglycerides
  "en:e471": {
    "name": "Mono- and diglycerides of fatty acids",
    "description": "Emulsifiers that help blend fats and water in processed foods.",
    "risks": "Generally considered safe; minor allergy risk.",
    "rating": 3
  },
  "e471": {
    "name": "Mono- and diglycerides of fatty acids",
    "description": "Emulsifiers that help blend fats and water in processed foods.",
    "risks": "Generally considered safe; minor allergy risk.",
    "rating": 3
  },
  "e_471": {
    "name": "Mono- and diglycerides of fatty acids",
    "description": "Emulsifiers that help blend fats and water in processed foods.",
    "risks": "Generally considered safe; minor allergy risk.",
    "rating": 3
  },

  // E202 - Potassium sorbate
  "en:e202": {
    "name": "Potassium sorbate",
    "description": "A preservative used to prevent mold and yeast growth in foods.",
    "risks": "May cause mild allergic reactions in sensitive individuals.",
    "rating": 3
  },
  "e202": {
    "name": "Potassium sorbate",
    "description": "A preservative used to prevent mold and yeast growth in foods.",
    "risks": "May cause mild allergic reactions in sensitive individuals.",
    "rating": 3
  },
  "e_202": {
    "name": "Potassium sorbate",
    "description": "A preservative used to prevent mold and yeast growth in foods.",
    "risks": "May cause mild allergic reactions in sensitive individuals.",
    "rating": 3
  },

  // E500ii - Sodium hydrogen carbonate
  "en:e500ii": {
    "name": "Sodium hydrogen carbonate",
    "description": "Also known as baking soda, used as a raising agent or acidity regulator.",
    "risks": "Excessive intake may disturb acid-base balance in the body.",
    "rating": 2
  },
  "e500ii": {
    "name": "Sodium hydrogen carbonate",
    "description": "Also known as baking soda, used as a raising agent or acidity regulator.",
    "risks": "Excessive intake may disturb acid-base balance in the body.",
    "rating": 2
  },
  "e_500ii": {
    "name": "Sodium hydrogen carbonate",
    "description": "Also known as baking soda, used as a raising agent or acidity regulator.",
    "risks": "Excessive intake may disturb acid-base balance in the body.",
    "rating": 2
  },

  // E412 - Guar gum
  "en:e412": {
    "name": "Guar gum",
    "description": "A thickening and stabilizing agent extracted from guar beans.",
    "risks": "May cause bloating or digestive discomfort if overconsumed.",
    "rating": 2
  },
  "e412": {
    "name": "Guar gum",
    "description": "A thickening and stabilizing agent extracted from guar beans.",
    "risks": "May cause bloating or digestive discomfort if overconsumed.",
    "rating": 2
  },
  "e_412": {
    "name": "Guar gum",
    "description": "A thickening and stabilizing agent extracted from guar beans.",
    "risks": "May cause bloating or digestive discomfort if overconsumed.",
    "rating": 2
  },

  // E450 - Diphosphates
  "en:e450": {
    "name": "Diphosphates",
    "description": "Used as emulsifiers, leavening agents, and acidity regulators.",
    "risks": "Excess may impact calcium metabolism in sensitive individuals.",
    "rating": 4
  },
  "e450": {
    "name": "Diphosphates",
    "description": "Used as emulsifiers, leavening agents, and acidity regulators.",
    "risks": "Excess may impact calcium metabolism in sensitive individuals.",
    "rating": 4
  },
  "e_450": {
    "name": "Diphosphates",
    "description": "Used as emulsifiers, leavening agents, and acidity regulators.",
    "risks": "Excess may impact calcium metabolism in sensitive individuals.",
    "rating": 4
  },

  // E440 - Pectins
  "en:e440": {
    "name": "Pectins",
    "description": "Natural gelling agents found in fruits; used in jams and jellies.",
    "risks": "Generally safe; may cause mild digestive effects if overconsumed.",
    "rating": 1
  },
  "e440": {
    "name": "Pectins",
    "description": "Natural gelling agents found in fruits; used in jams and jellies.",
    "risks": "Generally safe; may cause mild digestive effects if overconsumed.",
    "rating": 1
  },
  "e_440": {
    "name": "Pectins",
    "description": "Natural gelling agents found in fruits; used in jams and jellies.",
    "risks": "Generally safe; may cause mild digestive effects if overconsumed.",
    "rating": 1
  },

  // E300 - Ascorbic acid
  "en:e300": {
    "name": "Ascorbic acid",
    "description": "Vitamin C; used as an antioxidant and nutrient supplement.",
    "risks": "Generally safe; very high intake may cause digestive discomfort.",
    "rating": 1
  },
  "e300": {
    "name": "Ascorbic acid",
    "description": "Vitamin C; used as an antioxidant and nutrient supplement.",
    "risks": "Generally safe; very high intake may cause digestive discomfort.",
    "rating": 1
  },
  "e_300": {
    "name": "Ascorbic acid",
    "description": "Vitamin C; used as an antioxidant and nutrient supplement.",
    "risks": "Generally safe; very high intake may cause digestive discomfort.",
    "rating": 1
  },

  // E407 - Carrageenan
  "en:e407": {
    "name": "Carrageenan",
    "description": "Thickener and stabilizer derived from red seaweed.",
    "risks": "Potential digestive inflammation in sensitive individuals.",
    "rating": 5
  },
  "e407": {
    "name": "Carrageenan",
    "description": "Thickener and stabilizer derived from red seaweed.",
    "risks": "Potential digestive inflammation in sensitive individuals.",
    "rating": 5
  },
  "e_407": {
    "name": "Carrageenan",
    "description": "Thickener and stabilizer derived from red seaweed.",
    "risks": "Potential digestive inflammation in sensitive individuals.",
    "rating": 5
  },

  // E250 - Sodium nitrite
  "en:e250": {
    "name": "Sodium nitrite",
    "description": "Used in cured meats as preservative and color fixative.",
    "risks": "High intake may form carcinogenic nitrosamines; use with caution.",
    "rating": 8
  },
  "e250": {
    "name": "Sodium nitrite",
    "description": "Used in cured meats as preservative and color fixative.",
    "risks": "High intake may form carcinogenic nitrosamines; use with caution.",
    "rating": 8
  },
  "e_250": {
    "name": "Sodium nitrite",
    "description": "Used in cured meats as preservative and color fixative.",
    "risks": "High intake may form carcinogenic nitrosamines; use with caution.",
    "rating": 8
  },

  // E331 - Sodium citrates
  "en:e331": {
    "name": "Sodium citrates",
    "description": "Used as acidity regulators, emulsifiers, and antioxidants.",
    "risks": "Generally safe; excessive intake may affect sodium balance.",
    "rating": 2
  },
  "e331": {
    "name": "Sodium citrates",
    "description": "Used as acidity regulators, emulsifiers, and antioxidants.",
    "risks": "Generally safe; excessive intake may affect sodium balance.",
    "rating": 2
  },
  "e_331": {
    "name": "Sodium citrates",
    "description": "Used as acidity regulators, emulsifiers, and antioxidants.",
    "risks": "Generally safe; excessive intake may affect sodium balance.",
    "rating": 2
  },

  // E14xx - Modified starch
  "en:e14xx": {
    "name": "Modified starch",
    "description": "Starches chemically or physically modified for improved properties.",
    "risks": "Generally safe; minimal concern.",
    "rating": 2
  },
  "e14xx": {
    "name": "Modified starch",
    "description": "Starches chemically or physically modified for improved properties.",
    "risks": "Generally safe; minimal concern.",
    "rating": 2
  },
  "e_14xx": {
    "name": "Modified starch",
    "description": "Starches chemically or physically modified for improved properties.",
    "risks": "Generally safe; minimal concern.",
    "rating": 2
  },

  // E270 - Lactic acid
  "en:e270": {
    "name": "Lactic acid",
    "description": "Naturally occurring acid used as a preservative and flavoring.",
    "risks": "Safe for most people; may cause mild stomach upset in some.",
    "rating": 2
  },
  "e270": {
    "name": "Lactic acid",
    "description": "Naturally occurring acid used as a preservative and flavoring.",
    "risks": "Safe for most people; may cause mild stomach upset in some.",
    "rating": 2
  },
  "e_270": {
    "name": "Lactic acid",
    "description": "Naturally occurring acid used as a preservative and flavoring.",
    "risks": "Safe for most people; may cause mild stomach upset in some.",
    "rating": 2
  },

  // E422 - Glycerol
  "en:e422": {
    "name": "Glycerol",
    "description": "Used as a humectant, sweetener, and solvent.",
    "risks": "High amounts may have laxative effect.",
    "rating": 3
  },
  "e422": {
    "name": "Glycerol",
    "description": "Used as a humectant, sweetener, and solvent.",
    "risks": "High amounts may have laxative effect.",
    "rating": 3
  },
  "e_422": {
    "name": "Glycerol",
    "description": "Used as a humectant, sweetener, and solvent.",
    "risks": "High amounts may have laxative effect.",
    "rating": 3
  },

  // E129 - Allura red
  "en:e129": {
    "name": "Allura red",
    "description": "Synthetic red coloring used in candies, drinks, and snacks.",
    "risks": "May cause hyperactivity in children; allergy risk.",
    "rating": 6
  },
  "e129": {
    "name": "Allura red",
    "description": "Synthetic red coloring used in candies, drinks, and snacks.",
    "risks": "May cause hyperactivity in children; allergy risk.",
    "rating": 6
  },
  "e_129": {
    "name": "Allura red",
    "description": "Synthetic red coloring used in candies, drinks, and snacks.",
    "risks": "May cause hyperactivity in children; allergy risk.",
    "rating": 6
  },

  // E150c - Ammonia caramel
  "en:e150c": {
    "name": "Ammonia caramel",
    "description": "Brown coloring used in soft drinks and sauces.",
    "risks": "Contains potential contaminants from ammonia processing.",
    "rating": 5
  },
  "e150c": {
    "name": "Ammonia caramel",
    "description": "Brown coloring used in soft drinks and sauces.",
    "risks": "Contains potential contaminants from ammonia processing.",
    "rating": 5
  },
  "e_150c": {
    "name": "Ammonia caramel",
    "description": "Brown coloring used in soft drinks and sauces.",
    "risks": "Contains potential contaminants from ammonia processing.",
    "rating": 5
  },

  // E150d - Sulphite ammonia caramel
  "en:e150d": {
    "name": "Sulphite ammonia caramel",
    "description": "Caramel coloring produced using sulfite/ammonia processes; used to give brown/amber color in soft drinks and sauces.",
    "risks": "May contain sulfite residues; some processes raise concerns about contaminants formed during production.",
    "rating": 6
  },
  "e150d": {
    "name": "Sulphite ammonia caramel",
    "description": "Caramel coloring produced using sulfite/ammonia processes; used to give brown/amber color in soft drinks and sauces.",
    "risks": "May contain sulfite residues; some processes raise concerns about contaminants formed during production.",
    "rating": 6
  },
  "e_150d": {
    "name": "Sulphite ammonia caramel",
    "description": "Caramel coloring produced using sulfite/ammonia processes; used to give brown/amber color in soft drinks and sauces.",
    "risks": "May contain sulfite residues; some processes raise concerns about contaminants formed during production.",
    "rating": 6
  },

  // E102 - Tartrazine
  "en:e102": {
    "name": "Tartrazine",
    "description": "Synthetic yellow coloring used in candies, drinks, and processed foods.",
    "risks": "May trigger allergies or hyperactivity in children.",
    "rating": 6
  },
  "e102": {
    "name": "Tartrazine",
    "description": "Synthetic yellow coloring used in candies, drinks, and processed foods.",
    "risks": "May trigger allergies or hyperactivity in children.",
    "rating": 6
  },
  "e_102": {
    "name": "Tartrazine",
    "description": "Synthetic yellow coloring used in candies, drinks, and processed foods.",
    "risks": "May trigger allergies or hyperactivity in children.",
    "rating": 6
  },

  // E211 - Sodium benzoate
  "en:e211": {
    "name": "Sodium benzoate",
    "description": "Preservative that prevents growth of microbes in acidic foods.",
    "risks": "May form benzene under certain conditions; generally low risk.",
    "rating": 5
  },
  "e211": {
    "name": "Sodium benzoate",
    "description": "Preservative that prevents growth of microbes in acidic foods.",
    "risks": "May form benzene under certain conditions; generally low risk.",
    "rating": 5
  },
  "e_211": {
    "name": "Sodium benzoate",
    "description": "Preservative that prevents growth of microbes in acidic foods.",
    "risks": "May form benzene under certain conditions; generally low risk.",
    "rating": 5
  },

  // E955 - Sucralose
  "en:e955": {
    "name": "Sucralose",
    "description": "Artificial sweetener used as a sugar substitute.",
    "risks": "Generally safe; may affect gut microbiome at very high doses.",
    "rating": 4
  },
  "e955": {
    "name": "Sucralose",
    "description": "Artificial sweetener used as a sugar substitute.",
    "risks": "Generally safe; may affect gut microbiome at very high doses.",
    "rating": 4
  },
  "e_955": {
    "name": "Sucralose",
    "description": "Artificial sweetener used as a sugar substitute.",
    "risks": "Generally safe; may affect gut microbiome at very high doses.",
    "rating": 4
  },

  // E133 - Brilliant blue
  "en:e133": {
    "name": "Brilliant blue FCF",
    "description": "Synthetic blue coloring used in drinks, candies, and snacks.",
    "risks": "May trigger allergy or hyperactivity in sensitive individuals.",
    "rating": 5
  },
  "e133": {
    "name": "Brilliant blue FCF",
    "description": "Synthetic blue coloring used in drinks, candies, and snacks.",
    "risks": "May trigger allergy or hyperactivity in sensitive individuals.",
    "rating": 5
  },
  "e_133": {
    "name": "Brilliant blue FCF",
    "description": "Synthetic blue coloring used in drinks, candies, and snacks.",
    "risks": "May trigger allergy or hyperactivity in sensitive individuals.",
    "rating": 5
  },

  // E428 - Gelatine
  "en:e428": {
    "name": "Gelatine",
    "description": "Protein derived from animal collagen; used as a gelling agent.",
    "risks": "May be unsuitable for vegetarians or those with religious restrictions.",
    "rating": 2
  },
  "e428": {
    "name": "Gelatine",
    "description": "Protein derived from animal collagen; used as a gelling agent.",
    "risks": "May be unsuitable for vegetarians or those with religious restrictions.",
    "rating": 2
  },
  "e_428": {
    "name": "Gelatine",
    "description": "Protein derived from animal collagen; used as a gelling agent.",
    "risks": "May be unsuitable for vegetarians or those with religious restrictions.",
    "rating": 2
  },

  // E160c - Paprika extract
  "en:e160c": {
    "name": "Paprika extract",
    "description": "Natural red/orange coloring extracted from paprika.",
    "risks": "Generally safe; minor allergy risk.",
    "rating": 2
  },
  "e160c": {
    "name": "Paprika extract",
    "description": "Natural red/orange coloring extracted from paprika.",
    "risks": "Generally safe; minor allergy risk.",
    "rating": 2
  },
  "e_160c": {
    "name": "Paprika extract",
    "description": "Natural red/orange coloring extracted from paprika.",
    "risks": "Generally safe; minor allergy risk.",
    "rating": 2
  },

  // E160a - Carotene
  "en:e160a": {
    "name": "Carotene",
    "description": "Natural pigment and vitamin A precursor.",
    "risks": "Safe in normal dietary amounts.",
    "rating": 1
  },
  "e160a": {
    "name": "Carotene",
    "description": "Natural pigment and vitamin A precursor.",
    "risks": "Safe in normal dietary amounts.",
    "rating": 1
  },
  "e_160a": {
    "name": "Carotene",
    "description": "Natural pigment and vitamin A precursor.",
    "risks": "Safe in normal dietary amounts.",
    "rating": 1
  },

  // E414 - Acacia gum
  "en:e414": {
    "name": "Acacia gum",
    "description": "Gum derived from acacia tree; used as thickener and stabilizer.",
    "risks": "Generally safe; may cause mild digestive effects.",
    "rating": 2
  },
  "e414": {
    "name": "Acacia gum",
    "description": "Gum derived from acacia tree; used as thickener and stabilizer.",
    "risks": "Generally safe; may cause mild digestive effects.",
    "rating": 2
  },
  "e_414": {
    "name": "Acacia gum",
    "description": "Gum derived from acacia tree; used as thickener and stabilizer.",
    "risks": "Generally safe; may cause mild digestive effects.",
    "rating": 2
  },

  // E621 - MSG
  "en:e621": {
    "name": "Monosodium glutamate (MSG)",
    "description": "Flavor enhancer used in processed foods and Asian cuisine.",
    "risks": "May cause mild reactions in sensitive individuals (headache, flushing).",
    "rating": 5
  },
  "e621": {
    "name": "Monosodium glutamate (MSG)",
    "description": "Flavor enhancer used in processed foods and Asian cuisine.",
    "risks": "May cause mild reactions in sensitive individuals (headache, flushing).",
    "rating": 5
  },
  "e_621": {
    "name": "Monosodium glutamate (MSG)",
    "description": "Flavor enhancer used in processed foods and Asian cuisine.",
    "risks": "May cause mild reactions in sensitive individuals (headache, flushing).",
    "rating": 5
  },

  // E341 - Calcium phosphates
  "en:e341": {
    "name": "Calcium phosphates",
    "description": "Used as acidity regulators, anti-caking agents, and supplements.",
    "risks": "Generally safe; excessive intake may affect calcium balance.",
    "rating": 2
  },
  "e341": {
    "name": "Calcium phosphates",
    "description": "Used as acidity regulators, anti-caking agents, and supplements.",
    "risks": "Generally safe; excessive intake may affect calcium balance.",
    "rating": 2
  },
  "e_341": {
    "name": "Calcium phosphates",
    "description": "Used as acidity regulators, anti-caking agents, and supplements.",
    "risks": "Generally safe; excessive intake may affect calcium balance.",
    "rating": 2
  },

  // E296 - Malic acid
  "en:e296": {
    "name": "Malic acid",
    "description": "Natural acid used as flavoring and acidity regulator.",
    "risks": "Safe for most people; may cause mild stomach upset.",
    "rating": 2
  },
  "e296": {
    "name": "Malic acid",
    "description": "Natural acid used as flavoring and acidity regulator.",
    "risks": "Safe for most people; may cause mild stomach upset.",
    "rating": 2
  },
  "e_296": {
    "name": "Malic acid",
    "description": "Natural acid used as flavoring and acidity regulator.",
    "risks": "Safe for most people; may cause mild stomach upset.",
    "rating": 2
  },

  // E410 - Locust bean gum
  "en:e410": {
    "name": "Locust bean gum",
    "description": "Thickening and stabilizing agent derived from carob tree seeds.",
    "risks": "May cause digestive discomfort if consumed in large amounts.",
    "rating": 2
  },
  "e410": {
    "name": "Locust bean gum",
    "description": "Thickening and stabilizing agent derived from carob tree seeds.",
    "risks": "May cause digestive discomfort if consumed in large amounts.",
    "rating": 2
  },
  "e_410": {
    "name": "Locust bean gum",
    "description": "Thickening and stabilizing agent derived from carob tree seeds.",
    "risks": "May cause digestive discomfort if consumed in large amounts.",
    "rating": 2
  },

  // E450i - Disodium diphosphate
  "en:e450i": {
    "name": "Disodium diphosphate",
    "description": "Leavening agent and acidity regulator used in baked goods.",
    "risks": "Excessive consumption may affect mineral balance.",
    "rating": 3
  },
  "e450i": {
    "name": "Disodium diphosphate",
    "description": "Leavening agent and acidity regulator used in baked goods.",
    "risks": "Excessive consumption may affect mineral balance.",
    "rating": 3
  },
  "e_450i": {
    "name": "Disodium diphosphate",
    "description": "Leavening agent and acidity regulator used in baked goods.",
    "risks": "Excessive consumption may affect mineral balance.",
    "rating": 3
  },

  // E503 - Ammonium carbonates
  "en:e503": {
    "name": "Ammonium carbonates",
    "description": "Leavening agents used in baked goods; decompose to release carbon dioxide when heated.",
    "risks": "Generally low risk at typical food levels; inhalation of fine powders may irritate respiratory tract.",
    "rating": 2
  },
  "e503": {
    "name": "Ammonium carbonates",
    "description": "Leavening agents used in baked goods; decompose to release carbon dioxide when heated.",
    "risks": "Generally low risk at typical food levels; inhalation of fine powders may irritate respiratory tract.",
    "rating": 2
  },
  "e_503": {
    "name": "Ammonium carbonates",
    "description": "Leavening agents used in baked goods; decompose to release carbon dioxide when heated.",
    "risks": "Generally low risk at typical food levels; inhalation of fine powders may irritate respiratory tract.",
    "rating": 2
  }
};
