Feature: expected store price schema validation

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
  Scenario: expected store price data mapping validation

    * print generatedPayloads
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload})))
    * set expected_store_price
      |path                                    |value |
      |regular_secondary_description           |"null"|
      |regular_equalized_price_denomination    |"#(app_util.calculate_equalized_price_denomination(_$.unit_size_cd,_$.unit_per_cd,_$.regular_price_amt,_$.regular_nfor_cnt,_$.unit_factor_amt))"|
      |unit_size_cd                            |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].untPrcSizeCd)"|
      |epc_promo_expiration_ts                 |"#((_$.event_type_cd == \"INSERT_PROMO\") ? epc.emergencyPriceChanges[0].promoExpirationDate : (_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].expiration_ts : (_$.event_type_cd == \"STORE_PRICE_FULL_LOAD_EVENT\" && _$.epc_type_txt == \"INSERT_LINKED_OFFER\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].expiration_ts : \"null\")"|
      |weight_promo_price_required_flg         |"null"|
      |order_by_dsc                            |"null"|
      |epc_regular_price_amt                   |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp[0].regular_price_amt : \"null\")"|
      |loyalty_flg                             |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].loyaltyFlag)"|
      |epc_linked_offer_cd                     |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp(\"14312\",item_id)[0].original_coupon_id.slice(-5) : _$.linked_offer_cd.isEmpty() ? \"null\" : _$.linked_offer_cd)"|
      |epc_calculated_regular_unit_price_amt   |"null"|
      |epc_regular_effective_ts                |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_effective_ts : \"null\")"|
      |epc_type_txt                            |"#(_$.coupon_type_cd.isEmpty() ? \"\" : \"INSERT_LINKED_OFFER\")"|
      |effective_date                          |"#(app_util.getEffectiveDate(_,_$.item_id))"|
      |facility_id                             |"#(app_util.calculateFacilityID(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].store,karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].division)[0].facility_id)"|
      |promo_quantity_limit_vlu                |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].maxCpnQty != null ? karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].maxCpnQty : \"null\")"|
      |calculated_promo_unit_price_amt         |"null"|
      |epc_promo_equalized_price_amt           |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_equalized_price_amt : \"null\")"|
      |linked_offer_cd                         |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].cpnNo != null ? karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].cpnNo : \"\")"|
      |real_time_price_adjustment_expiration_ts|"null"|
      |promo_secondary_description             |"null"|
      |restricted_sale_item_cd                 |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].rstSlsCd)"|
      |epc_promo_secondary_description         |"null"|
      |quantity_required_flg                   |"#ignore"|
      |coupon_type_cd                          |"#(_$.linked_offer_cd.isEmpty() ? \"\" : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].coupon_type_cd)"|
      |default_promo_desc                      |"null"|
      |e_vic_flag                              |"null"|
      |reference_nfor_cnt                      |"#(_ == \"null\" ? \"null\" : Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].referenceNFor))"|
      |epc_regular_expiration_ts               |"null"|
      |weight_regular_price_required_flg       |"null"|
      |epc_regular_equalized_price_unit       |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_equalized_price_unit : \"null\")"|
      |fsa_flg                                 |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].fsaFl == \"N\" ? \"N\" : \"null\")"|
      |promo_nfor_cnt                          |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoNFor != null ? Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoNFor) : \"null\")"|
      |promo_expiration_ts                     |"#(app_util.getPromoExpirationDate(_$.effective_date,_$.item_id))"|
      |epc_promo_equalized_price_denomination  |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_equalized_price_denomination : \"null\")"|
      |epc_regular_equalized_price_denomination|"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_equalized_price_denomination : \"null\")"|
      |regular_equalized_price_unit            |"PER GALLON"|
      |regular_effective_ts                    |"#(_$.effective_date)"|
      |label_cd                                |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].labelCode)"|
      |epc_promo_price_amt                     |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp(\"14312\",item_id)[0].promo_price_amt : \"null\")"|
      |epc_regular_default_description         |"null"|
      |regular_nfor_cnt                        |"#(Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].regularNFor))"|
      |health_saving_account_flg               |"null"|
      |promo_equalized_price_denomination      |"#(_$.promo_price_amt != \"null\" ? app_util.calculate_equalized_price_denomination(_$.unit_size_cd,_$.unit_per_cd,_$.promo_price_amt,_$.promo_nfor_cnt,_$.unit_factor_amt) : \"null\")"|
      |modified_ts                             |"#ignore"|
      |price_required_flg                      |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].prcReqFl)"|
      |promo_default_description               |"null"|
      |source_cd                               |"merchandising-price"|
      |women_infant_child_flg                  |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].wicFl)"|
      |cents_off_amt                           |"#((_$.linked_offer_cd.isEmpty() == false && _$.event_type_cd == \"STORE_PRICE_FULL_LOAD_EVENT\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].cents_off_amt : _$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? epc.emergencyPriceChanges[0].centsOffAmount : 0)"|
      |promo_equalized_price_amt               |"#ignore"|
      |epc_regular_nfor_cnt                    |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp[0].regular_nfor_cnt : \"null\")"|
      |epc_regular_secondary_description       |"null"|
      |get_qty                                 |"#(_$.linked_offer_cd.isEmpty() ? \"null\" : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].get_qty)"|
      |regular_equalized_price_amt             |"#ignore"|
      |regular_expiration_ts                   |"null"|
      |sell_by_dsc                             |"null"|
      |average_weight_per_unit_vlu             |"null"|
      |promo_price_amt                         |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoPrice != null ? Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoPrice) : \"null\")"|
      |epc_loyalty_flg                         |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.loyalty_flg : \"null\")"|
      |unit_factor_amt                         |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].untFtrAm)"|
      |unit_of_measure                         |"#(_ == \"null\" ? \"null\" : \"EA\")"|
      |epc_regular_equalized_price_amt         |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_equalized_price_amt : \"null\")"|
      |epc_default_promo_desc                  |"null"|
      |recall_flg                              |"null"|
      |fee_links_cd                            |"#ignore"|
      |unit_per_cd                             |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].untOvdCd)"|
      |epc_promo_default_description           |"null"|
      |promo_effective_ts                      |"#(_$.linked_offer_cd.isEmpty() ? \"null\" : _$.effective_date)"|
      |electronic_article_surveillance_cd      |"null"|
      |buy_qty                                 |"#(_$.linked_offer_cd.isEmpty() ? \"null\" : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].buy_qty)"|
      |pct_off_vlu                             |"#((_$.linked_offer_cd.isEmpty() == false && _$.event_type_cd == \"STORE_PRICE_FULL_LOAD_EVENT\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].pct_off_vlu : _$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? epc.emergencyPriceChanges[0].percentOffItems : 0)"|
      |item_id                                 |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _)[0].upc)"|
      |display_template_txt                    |"#(app_util.calculate_display_template_txt(_$.loyalty_flg,_$.promo_nfor_cnt,_$.promo_price_amt,_$.label_cd,_$.reference_price_amt))"|
      |tare_weight_cd                          |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].newTareCd)"|
      |epc_promo_effective_ts                  |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_effective_ts : \"null\")"|
      |epc_promo_quantity_limit_vlu            |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_quantity_limit_vlu : \"null\")"|
      |reduced_qty_cnt                         |"#(_$.linked_offer_cd.isEmpty() ? 0 : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].reduced_qty_cnt)"|
      |regular_equivalized_unit_price          |"null"|
      |epc_promo_nfor_cnt                      |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp[0].promo_nfor_cnt : \"null\")"|
      |calculated_regular_unit_price_amt       |"null"|
      |epc_calculated_promo_unit_price_amt     |"null"|
      |regular_default_description             |"null"|
      |event_type_cd                           |"#((_$.coupon_type_cd.isEmpty() == false && _$.promo_price_amt != \"null\" && _$.epc_promo_price_amt == \"null\") ? \"STORE_PRICE_FULL_LOAD_EVENT\" : (_$.coupon_type_cd.isEmpty() && _$.epc_type_txt.isEmpty()) ? \"STORE_PRICE_FULL_LOAD_EVENT\" : epc.emergencyPriceChanges[0].eventType)"|
      |reference_price_amt                     |"#(Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].referencePriceAmt))"|
      |upc_type                                |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].upcType)"|
      |promo_equivalized_unit_price            |"null"|
      |promo_equalized_price_unit              |"#ignore"|
      |epc_display_template_txt                |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.calculate_display_template_txt(_$.epc_loyalty_flg,_$.epc_promo_nfor_cnt,_$.epc_promo_price_amt,_$.label_cd,_$.reference_price_amt) : \"null\")"|
      |epc_promo_equalized_price_unit          |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_equalized_price_unit : \"null\")"|
      |reduced_price_amt                       |"#(_$.linked_offer_cd.isEmpty() ? 0 : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].reduced_price_amt)"|
      |real_time_price_adjustment_effective_ts |"#ignore"|
      |regular_price_amt                       |"#(Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].regularPrice))"|

#    * set expected_store_price
#      |path                                    |value |
#      |regular_secondary_description           |"null"|
#      |regular_equalized_price_denomination    |"#(app_util.calculate_equalized_price_denomination(_$.unit_size_cd,_$.unit_per_cd,_$.regular_price_amt,_$.regular_nfor_cnt,_$.unit_factor_amt))"|
#      |unit_size_cd                            |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].untPrcSizeCd)"|
#      |epc_promo_expiration_ts                 |"#((_$.event_type_cd == \"INSERT_PROMO\") ? epc.emergencyPriceChanges[0].promoExpirationDate : (_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].expiration_ts : (_$.event_type_cd == \"STORE_PRICE_FULL_LOAD_EVENT\" && _$.epc_type_txt == \"INSERT_LINKED_OFFER\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].expiration_ts : \"null\")"|
#      |weight_promo_price_required_flg         |"null"|
#      |order_by_dsc                            |"null"|
#      |epc_regular_price_amt                   |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp[0].regular_price_amt : \"null\")"|
#      |loyalty_flg                             |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].loyaltyFlag)"|
#      |epc_linked_offer_cd                     |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp(\"14312\",item_id)[0].original_coupon_id.slice(-5) : _$.linked_offer_cd.isEmpty() ? \"null\" : _$.linked_offer_cd)"|
#      |epc_calculated_regular_unit_price_amt   |"null"|
#      |epc_regular_effective_ts                |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_effective_ts : \"null\")"|
#      |epc_type_txt                            |"#(_$.coupon_type_cd.isEmpty() ? \"\" : \"INSERT_LINKED_OFFER\")"|
#      |effective_date                          |"#(app_util.getEffectiveDate(_,_$.item_id))"|
#      |facility_id                             |"#(app_util.calculateFacilityID(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].store,karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].division)[0].facility_id)"|
#      |promo_quantity_limit_vlu                |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].maxCpnQty != null ? karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].maxCpnQty : \"null\")"|
#      |calculated_promo_unit_price_amt         |"null"|
#      |epc_promo_equalized_price_amt           |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_equalized_price_amt : \"null\")"|
#      |linked_offer_cd                         |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].cpnNo != null ? karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].cpnNo : \"\")"|
#      |real_time_price_adjustment_expiration_ts|"null"|
#      |promo_secondary_description             |"null"|
#      |restricted_sale_item_cd                 |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].rstSlsCd)"|
#      |epc_promo_secondary_description         |"null"|
#      |quantity_required_flg                   |"#ignore"|
#      |coupon_type_cd                          |"#(_$.linked_offer_cd.isEmpty() ? \"\" : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].coupon_type_cd)"|
#      |default_promo_desc                      |"null"|
#      |e_vic_flag                              |"null"|
#      |reference_nfor_cnt                      |"#(_ == \"null\" ? \"null\" : Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].referenceNFor))"|
#      |epc_regular_expiration_ts               |"null"|
#      |weight_regular_price_required_flg       |"null"|
#      |epc_regular_equalized_price_unit       |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_equalized_price_unit : \"null\")"|
#      |fsa_flg                                 |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].fsaFl == \"N\" ? \"N\" : \"null\")"|
#      |promo_nfor_cnt                          |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoNFor != null ? Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoNFor) : \"null\")"|
#      |promo_expiration_ts                     |"#(app_util.getPromoExpirationDate(_$.effective_date,_$.item_id))"|
#      |epc_promo_equalized_price_denomination  |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_equalized_price_denomination : \"null\")"|
#      |epc_regular_equalized_price_denomination|"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_equalized_price_denomination : \"null\")"|
#      |regular_equalized_price_unit            |"PER GALLON"|
#      |regular_effective_ts                    |"#(_$.effective_date)"|
#      |label_cd                                |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].labelCode)"|
#      |epc_promo_price_amt                     |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp(\"14312\",item_id)[0].promo_price_amt : \"null\")"|
#      |epc_regular_default_description         |"null"|
#      |regular_nfor_cnt                        |"#(Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].regularNFor))"|
#      |health_saving_account_flg               |"null"|
#      |promo_equalized_price_denomination      |"#(_$.promo_price_amt != \"null\" ? app_util.calculate_equalized_price_denomination(_$.unit_size_cd,_$.unit_per_cd,_$.promo_price_amt,_$.promo_nfor_cnt,_$.unit_factor_amt) : \"null\")"|
#      |modified_ts                             |"#ignore"|
#      |price_required_flg                      |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].prcReqFl)"|
#      |promo_default_description               |"null"|
#      |source_cd                               |"merchandising-price"|
#      |women_infant_child_flg                  |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].wicFl)"|
#      |cents_off_amt                           |"#((_$.linked_offer_cd.isEmpty() == false && _$.event_type_cd == \"STORE_PRICE_FULL_LOAD_EVENT\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].cents_off_amt : _$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? epc.emergencyPriceChanges[0].centsOffAmount : 0)"|
#      |promo_equalized_price_amt               |"#ignore"|
#      |epc_regular_nfor_cnt                    |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp[0].regular_nfor_cnt : \"null\")"|
#      |epc_regular_secondary_description       |"null"|
#      |get_qty                                 |"#(_$.linked_offer_cd.isEmpty() ? \"null\" : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].get_qty)"|
#      |regular_equalized_price_amt             |"#ignore"|
#      |regular_expiration_ts                   |"null"|
#      |sell_by_dsc                             |"null"|
#      |average_weight_per_unit_vlu             |"null"|
#      |promo_price_amt                         |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoPrice != null ? Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].promoPrice) : \"null\")"|
#      |epc_loyalty_flg                         |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.loyalty_flg : \"null\")"|
#      |unit_factor_amt                         |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].untFtrAm)"|
#      |unit_of_measure                         |"#(_ == \"null\" ? \"null\" : \"EA\")"|
#      |epc_regular_equalized_price_amt         |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.regular_equalized_price_amt : \"null\")"|
#      |epc_default_promo_desc                  |"null"|
#      |recall_flg                              |"null"|
#      |fee_links_cd                            |"#ignore"|
#      |unit_per_cd                             |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].untOvdCd)"|
#      |epc_promo_default_description           |"null"|
#      |promo_effective_ts                      |"#(_$.linked_offer_cd.isEmpty() ? \"null\" : _$.effective_date)"|
#      |electronic_article_surveillance_cd      |"null"|
#      |buy_qty                                 |"#(_$.linked_offer_cd.isEmpty() ? \"null\" : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].buy_qty)"|
#      |pct_off_vlu                             |"#((_$.linked_offer_cd.isEmpty() == false && _$.event_type_cd == \"STORE_PRICE_FULL_LOAD_EVENT\") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].pct_off_vlu : _$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? epc.emergencyPriceChanges[0].percentOffItems : 0)"|
#      |item_id                                 |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _)[0].upc)"|
#      |display_template_txt                    |"#(app_util.calculate_display_template_txt(_$.loyalty_flg,_$.promo_nfor_cnt,_$.promo_price_amt,_$.label_cd,_$.reference_price_amt))"|
#      |tare_weight_cd                          |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].newTareCd)"|
#      |epc_promo_effective_ts                  |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_effective_ts : \"null\")"|
#      |epc_promo_quantity_limit_vlu            |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_quantity_limit_vlu : \"null\")"|
#      |reduced_qty_cnt                         |"#(_$.linked_offer_cd.isEmpty() ? 0 : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].reduced_qty_cnt)"|
#      |regular_equivalized_unit_price          |"null"|
#      |epc_promo_nfor_cnt                      |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.one_ppc_local_price_coupons_epc_lkp[0].promo_nfor_cnt : \"null\")"|
#      |calculated_regular_unit_price_amt       |"null"|
#      |epc_calculated_promo_unit_price_amt     |"null"|
#      |regular_default_description             |"null"|
#      |event_type_cd                           |"#((_$.coupon_type_cd.isEmpty() == false && _$.promo_price_amt != \"null\" && _$.epc_promo_price_amt == \"null\") ? \"STORE_PRICE_FULL_LOAD_EVENT\" : (_$.coupon_type_cd.isEmpty() && _$.epc_type_txt.isEmpty()) ? \"STORE_PRICE_FULL_LOAD_EVENT\" : epc.emergencyPriceChanges[0].eventType)"|
#      |reference_price_amt                     |"#(Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].referencePriceAmt))"|
#      |upc_type                                |"#(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].upcType)"|
#      |promo_equivalized_unit_price            |"null"|
#      |promo_equalized_price_unit              |"#ignore"|
#      |epc_display_template_txt                |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? app_util.calculate_display_template_txt(_$.epc_loyalty_flg,_$.epc_promo_nfor_cnt,_$.epc_promo_price_amt,_$.label_cd,_$.reference_price_amt) : \"null\")"|
#      |epc_promo_equalized_price_unit          |"#(_$.event_type_cd != \"STORE_PRICE_FULL_LOAD_EVENT\" ? _$.promo_equalized_price_unit : \"null\")"|
#      |reduced_price_amt                       |"#(_$.linked_offer_cd.isEmpty() ? 0 : app_util.query_one_ppc_local_price_linked_offer_details_lkp(\"014\",_$.linked_offer_cd)[0].reduced_price_amt)"|
#      |real_time_price_adjustment_effective_ts |"#ignore"|
#      |regular_price_amt                       |"#(Number(karate.filter(generatedPayloads,item => item.effDate == parser.parseDate(_$.effective_date,\"yyyy-MM-dd'T'HH:mm:ss'Z'\",\"MM/dd/yyyy\") && item.upc == _$.item_id)[0].regularPrice))"|