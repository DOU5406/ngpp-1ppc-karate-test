Feature: expected store price schema validation

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def app_util = karate.call('classpath:com/krogerqa/oneppc/commonfeatures/apputils.feature')
  Scenario: expected store price data mapping validation

    * print store_price
    * print generatedPayload
    * match store_price.regular_secondary_description == "null"
    * match store_price.regular_equalized_price_denomination == app_util.calculate_equalized_price_denomination(store_price.unit_size_cd,store_price.unit_per_cd,store_price.regular_price_amt,store_price.regular_nfor_cnt,store_price.unit_factor_amt)
    * match store_price.unit_size_cd == generatedPayload.untPrcSizeCd
    * match store_price.epc_promo_expiration_ts == (store_price.event_type_cd == "INSERT_PROMO") ? epc.emergencyPriceChanges[0].promoExpirationDate : (store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].expiration_ts : (store_price.event_type_cd == "STORE_PRICE_FULL_LOAD_EVENT" && store_price.epc_type_txt == "INSERT_LINKED_OFFER") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].expiration_ts : "null"
    * match store_price.weight_promo_price_required_flg == "null"
    * match store_price.order_by_dsc == "null"
    * match store_price.epc_regular_price_amt == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? app_util.one_ppc_local_price_coupons_epc_lkp("14312",store_price.item_id)[0].regular_price_amt : "null"
    * match store_price.loyalty_flg == generatedPayload.loyaltyFlag
    * match store_price.epc_linked_offer_cd == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? app_util.one_ppc_local_price_coupons_epc_lkp("14312",store_price.item_id)[0].original_coupon_id.slice(-5) : store_price.linked_offer_cd.isEmpty() ? "null" : store_price.linked_offer_cd
    * match store_price.epc_calculated_regular_unit_price_amt == "null"
    * match store_price.epc_regular_effective_ts == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.regular_effective_ts : "null"
    * match store_price.epc_type_txt == store_price.coupon_type_cd.isEmpty() ? "" : "INSERT_LINKED_OFFER"
    * match store_price.effective_date == parser.parseDate(generatedPayload.effDate,"MM/dd/yyyy","yyyy-MM-dd").concat("T00:00:00Z")
    * match store_price.facility_id == app_util.calculateFacilityID(generatedPayload.store,generatedPayload.division)[0].facility_id
    * match store_price.promo_quantity_limit_vlu == generatedPayload.maxCpnQty != null ? generatedPayload.maxCpnQty : "null"
    * match store_price.calculated_promo_unit_price_amt == "null"
#    * match store_price.epc_promo_equalized_price_amt == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.promo_equalized_price_amt : "null"
    * match store_price.linked_offer_cd == generatedPayload.cpnNo != null ? generatedPayload.cpnNo : ""
#    * match store_price.real_time_price_adjustment_expiration_ts == (store_price.linked_offer_cd.isEmpty() == true) ? "null" : app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].expiration_ts
    * match store_price.promo_secondary_description == "null"
    * match store_price.restricted_sale_item_cd == generatedPayload.rstSlsCd
    * match store_price.epc_promo_secondary_description == "null"
    * match store_price.quantity_required_flg == "N"
    * match store_price.coupon_type_cd == store_price.linked_offer_cd.isEmpty() ? "" : app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].coupon_type_cd
    * match store_price.default_promo_desc == "null"
    * match store_price.e_vic_flag == "null"
    * match store_price.reference_nfor_cnt == Number(generatedPayload.referenceNFor)
    * match store_price.epc_regular_expiration_ts == "null"
    * match store_price.weight_regular_price_required_flg == "null"
    * match store_price.epc_regular_equalized_price_unit == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.regular_equalized_price_unit : "null"
    * match store_price.fsa_flg == generatedPayload.fsaFl
    * match store_price.promo_nfor_cnt == store_price.promo_nfor_cnt != "null" ? Number(generatedPayload.promoNFor) : "null"
    * match store_price.promo_expiration_ts == store_price.promo_expiration_ts != "null" ? parser.parseDate(generatedPayload.promoExpirationDate,"MM/dd/yyyy","yyyy-MM-dd").concat("T04:59:59.999Z") : "null"
    * match store_price.epc_promo_equalized_price_denomination == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.promo_equalized_price_denomination : "null"
    * match store_price.epc_regular_equalized_price_denomination == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.regular_equalized_price_denomination : "null"
    * match store_price.regular_equalized_price_unit == "PER OUNCE"
    * match store_price.regular_effective_ts == store_price.effective_date
    * match store_price.label_cd == generatedPayload.labelCode
    * match store_price.epc_promo_price_amt == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? app_util.calculateEpcPromoPriceAmt(epc.emergencyPriceChanges[0].percentOffItems,store_price.epc_regular_price_amt) : "null"
    * match store_price.epc_regular_default_description == "null"
    * match store_price.regular_nfor_cnt == Number(generatedPayload.regularNFor)
    * match store_price.health_saving_account_flg == "null"
    * match store_price.promo_equalized_price_denomination == store_price.promo_price_amt != "null" ? app_util.calculate_equalized_price_denomination(store_price.unit_size_cd,store_price.unit_per_cd,store_price.promo_price_amt,store_price.promo_nfor_cnt,store_price.unit_factor_amt) : "null"
#    * match store_price.modified_ts ==
    * match store_price.price_required_flg == generatedPayload.prcReqFl
    * match store_price.promo_default_description == "null"
    * match store_price.source_cd == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? "NGPP.PPCREALTIMEPRICE" :"merchandising-price"
    * match store_price.women_infant_child_flg == generatedPayload.wicFl
    * match store_price.cents_off_amt == (store_price.linked_offer_cd.isEmpty() == false && store_price.event_type_cd == "STORE_PRICE_FULL_LOAD_EVENT") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].cents_off_amt : (store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" && epc.emergencyPriceChanges[0].centsOffAmount != null) ? epc.emergencyPriceChanges[0].centsOffAmount : 0
#    * match store_price.promo_equalized_price_amt == "null"
    * match store_price.epc_regular_nfor_cnt == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? app_util.one_ppc_local_price_coupons_epc_lkp("14312",store_price.item_id)[0].regular_nfor_cnt : "null"
    * match store_price.epc_regular_secondary_description == "null"
    * match store_price.get_qty == store_price.linked_offer_cd.isEmpty() ? "null" : app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].get_qty
#    * match store_price.regular_equalized_price_amt == "null"
    * match store_price.regular_expiration_ts == "null"
    * match store_price.sell_by_dsc == "null"
    * match store_price.average_weight_per_unit_vlu == "null"
    * match store_price.promo_price_amt == (store_price.promo_price_amt != "null") ? Number(generatedPayload.promoPrice) : "null"
    * match store_price.unit_factor_amt == generatedPayload.untFtrAm
    * match store_price.unit_of_measure == store_price.unit_of_measure == "null" ? "null" : "EA"
#    * match store_price.epc_regular_equalized_price_amt == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.regular_equalized_price_amt : "null"
    * match store_price.epc_default_promo_desc == "null"
    * match store_price.recall_flg == "null"
#    * match store_price.fee_links_cd == "null"
    * match store_price.unit_per_cd == generatedPayload.untOvdCd
    * match store_price.epc_promo_default_description == "null"
    * match store_price.promo_effective_ts == store_price.linked_offer_cd.isEmpty() ? "null" : store_price.effective_date
    * match store_price.electronic_article_surveillance_cd == generatedPayload.easCd
    * match store_price.buy_qty == store_price.linked_offer_cd.isEmpty() ? "null" : app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].buy_qty
    * match store_price.pct_off_vlu == (store_price.linked_offer_cd.isEmpty() == false && store_price.event_type_cd == "STORE_PRICE_FULL_LOAD_EVENT") ? app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].pct_off_vlu : store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? (epc.emergencyPriceChanges[0].percentOffItems)*100 : 0
    * match store_price.item_id == generatedPayload.upc
    * match store_price.display_template_txt == app_util.calculate_display_template_txt(store_price.loyalty_flg,store_price.promo_nfor_cnt,store_price.promo_price_amt,store_price.label_cd,store_price.reference_price_amt)
    * match store_price.tare_weight_cd == generatedPayload.newTareCd
    * match store_price.epc_promo_effective_ts == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? app_util.one_ppc_local_price_coupons_epc_lkp("14312",store_price.item_id)[0].effective_date : "null"
    * match store_price.epc_promo_quantity_limit_vlu == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.promo_quantity_limit_vlu : "null"
#    * match store_price.reduced_qty_cnt == store_price.linked_offer_cd.isEmpty() ? 0 : app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].reduced_qty_cnt
    * match store_price.regular_equivalized_unit_price == "null"
    * match store_price.epc_promo_nfor_cnt == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? app_util.one_ppc_local_price_coupons_epc_lkp("14312",store_price.item_id)[0].promo_nfor_cnt : "null"
    * match store_price.calculated_regular_unit_price_amt == "null"
    * match store_price.epc_calculated_promo_unit_price_amt == "null"
    * match store_price.regular_default_description == "null"
    * match store_price.event_type_cd == (store_price.coupon_type_cd.isEmpty() == false && store_price.promo_price_amt != "null" && store_price.epc_promo_price_amt == "null") ? "STORE_PRICE_FULL_LOAD_EVENT" : (store_price.coupon_type_cd.isEmpty() && store_price.epc_type_txt.isEmpty()) ? "STORE_PRICE_FULL_LOAD_EVENT" : epc.emergencyPriceChanges[0].eventType
    * match store_price.reference_price_amt == Number(generatedPayload.referencePriceAmt)
    * match store_price.upc_type == generatedPayload.upcType
    * match store_price.promo_equivalized_unit_price == "null"
    * match store_price.promo_equalized_price_unit == store_price.epc_type_txt.isEmpty() ? "null" : "PER OUNCE"
    * match store_price.epc_display_template_txt == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? app_util.calculate_display_template_txt(store_price.epc_loyalty_flg,store_price.epc_promo_nfor_cnt,store_price.epc_promo_price_amt,store_price.label_cd,store_price.reference_price_amt) : "null"
    * match store_price.epc_promo_equalized_price_unit == store_price.event_type_cd != "STORE_PRICE_FULL_LOAD_EVENT" ? store_price.promo_equalized_price_unit : "null"
    * match store_price.reduced_price_amt == store_price.linked_offer_cd.isEmpty() ? 0 : app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",store_price.linked_offer_cd)[0].reduced_price_amt
#    * match store_price.real_time_price_adjustment_effective_ts == store_price.effective_date
    * match store_price.regular_price_amt == Number(generatedPayload.regularPrice)
