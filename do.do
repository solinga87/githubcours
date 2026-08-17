clear all
set more off
set matsize 800
cd "C:\cours magistère 2\rapport économétrie\estimation"

*capture log close						 
*log using fichier_log.log, text replace   

use base4

egen id = group(v1)

xtset id year

drop if year == 1990

gen produit = flux_entr*indice
gen fva_percent = fva/exportation
gen dvx_percent = dvx/exportation
gen gvc_percent = fva_percent + dvx_percent
gen lnfva_percent = log(fva_percent)
gen lndvx_percent = log(dvx_percent)
gen lngvc_percent = log(gvc_percent)
tab year, gen(dum)
tab type, gen(typ)
gen group = 1 if typ1 == 1
replace group = 0 if group == .
gen def = flux_entr*group
gen der = pr*group
gen nt = natural_rents*group
gen ft = remittances*group
replace tr1 = typ1*remittances
replace tr2 = typ2*remittances
replace tr4 = typ4*remittances

*** Test de la présence d'effet spécifique
xtreg gvc produit_stand remittances natural_rents gdp_growth HC  ouverture i.year , re vce(cluster id)

*** choix du modèle
** Test de Hausman
xtreg gvc produit_stand remittances natural_rents gdp_growth HC  ouverture i.year , fe
eststo fe
xtreg gvc produit_stand remittances natural_rents gdp_growth HC  ouverture i.year , re
eststo re
hausman fe re 


** modèle à effet aléatoire correlé

bys year: egen min_ind = min(indice)
bys year: egen max_ind = max(indice)
gen pr = 100 * (indice - min_ind) / (max_ind - min_ind)
gen produit_stand = flux_entr*pr
gen produit_stand_mil = flux_mil*pr
gen d = 1 if flux_entr !=. & remittances !=. & natural_rents !=. & gdp_growth !=. & HC !=. & ouverture !=.
replace d = 0 if d ==.

bys id: egen mean_rem1 = mean(remittances*d)
bys id: egen mean_nat2 = mean(natural_rents*d)
bys id: egen mean_gcf = mean(gcf_gdp)
bys id: egen mean_credi = mean(credit_private)
bys id: egen mean_hc = mean(HC*d)
bys id: egen mean_ouv = mean(ouverture*d)
bys id: egen mean_gdp = mean(GDP_per_capita)
bys id: egen mean_prod = mean(produit)
bys id: egen mean_growth = mean(gdp_growth*d)
bys id: egen mean_pro_stand = mean(produit_stand)
bys id: egen mean_flux_entr = mean(flux_entr*d)
bys id: egen mean_dum2 = mean(dum2*d)
bys id: egen mean_dum3 = mean(dum3*d)
bys id: egen mean_dum4 = mean(dum4*d)
bys id: egen mean_dum5 = mean(dum5*d)
bys id: egen mean_group = mean(group*d)
bys id: egen mean_pr = mean(pr*d)
bys id: egen mean_def = mean(def*d)
bys id: egen mean_der = mean(der*d)
bys id: egen mean_lngvc_perc = mean(lngvc_percent*d)
bys id: egen mean_pod_stand_mil = mean(produit_stand_mil*d)


xtreg gvc produit_stand remittances natural_rents gdp_growth HC ouverture dum2 dum3 dum4 dum5 mean_pro_stand mean_hc mean_nat2 mean_ouv mean_rem1 mean_growth mean_dum2 mean_dum3 mean_dum4 mean_dum5, fe robust

**** Effet fixe
xtreg gvc flux_ent remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg dvx flux_ent remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg fva flux_ent remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg gvc pr remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg dvx pr remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg fva pr remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg gvc produit_stand remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg dvx produit_stand remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

xtreg fva produit_stand remittances natural_rents gdp_growth HC  ouverture i.year , fe vce(cluster id)

*** Hétérogénéités
**pays développés

xtreg gvc produit_stand remittances natural_rents gdp_growth HC  ouverture i.year if group == 1, fe vce(cluster id)

xtreg dvx produit_stand remittances natural_rents gdp_growth HC  ouverture i.year if group == 1, fe vce(cluster id)

xtreg fva produit_stand remittances natural_rents gdp_growth HC  ouverture i.year if group == 1, fe vce(cluster id)

** pays en développement

xtreg gvc produit_stand remittances natural_rents gdp_growth HC  ouverture i.year if group == 0, fe vce(cluster id)

xtreg dvx produit_stand remittances natural_rents gdp_growth HC  ouverture i.year if group == 0, fe vce(cluster id)

xtreg fva produit_stand remittances natural_rents gdp_growth HC  ouverture i.year if group == 0, fe vce(cluster id)

***** Robustesse : variables instrumentales
** instrument 
gen z = avexpr* flux_entr1

*pays développés

xtivreg2 gvc ( produit_stand = z ) gdp_growth remittances HC ouverture natural_rents  dum2 dum3 dum4 dum5 if group == 1, fe robust ffirst

* pays en développement

xtivreg2 gvc ( produit_stand = z ) gdp_growth remittances HC ouverture natural_rents  dum2 dum3 dum4 dum5 if group == 0, fe robust ffirst










