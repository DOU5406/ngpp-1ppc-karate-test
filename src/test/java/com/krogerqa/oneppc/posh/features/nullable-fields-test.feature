Feature: Validate fields in the Azure POSH can be updated to a null value
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @regression
  Scenario Outline: upsert_price_info event to null promo field over an existing item linked to promo
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = "L"
    * set upsert_price_info_payload.labelCode = 'R014'
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.promoPrice = '24.75'
    * set upsert_price_info_payload.promoNFor = '1'
    * set upsert_price_info_payload.promoEffectiveDate = '10/01/2024'
    * set upsert_price_info_payload.promoExpirationDate = '12/01/2024'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referencePriceAmt = "15.5"
    * set upsert_price_info_payload.referenceNFor = 3
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Read and mock the second test payload to overwrite the fields to a "null" value
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = null
    * set upsert_price_info_payload.labelCode = null
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.promoPrice = null
    * set upsert_price_info_payload.promoNFor = null
    * set upsert_price_info_payload.promoEffectiveDate = null
    * set upsert_price_info_payload.promoExpirationDate = null
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referencePriceAmt = null
    * set upsert_price_info_payload.referenceNFor = null
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 29.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    Examples:
      | api-event-call                     | type-of-event                   | upc             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "9988774593006" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "9988774593007" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "9988774593008" |

  @regression
  Scenario Outline: Validate "cpnNo", "untFtrAm", "untPrcSizeCd"untOvdCd", "easCd", "wicFl", "depPluNo", "prcReqFl", "itmReqFl", "newTareCd",  "rstSlsCd" and "fsaFl" supporting null
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = "L"
    * set upsert_price_info_payload.labelCode = 'R014'
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.cpnNo = 527353
    * set upsert_price_info_payload.untFtrAm = 10
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "A"
    * set upsert_price_info_payload.easCd = "S"
    * set upsert_price_info_payload.wicFl = "Y"
    * set upsert_price_info_payload.depPluNo = "1234"
    * set upsert_price_info_payload.prcReqFl = "N"
    * set upsert_price_info_payload.itmReqFl = "N"
    * set upsert_price_info_payload.newTareCd = 15
    * set upsert_price_info_payload.rstSlsCd = 10
    * set upsert_price_info_payload.fsaFl = "N"
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Read and mock the second test payload to overwrite the fields to a "null" value
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = "L"
    * set upsert_price_info_payload.labelCode = 'R014'
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.cpnNo = null
    * set upsert_price_info_payload.untFtrAm = null
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.wicFl = null
    * set upsert_price_info_payload.depPluNo = null
    * set upsert_price_info_payload.prcReqFl = null
    * set upsert_price_info_payload.itmReqFl = null
    * set upsert_price_info_payload.newTareCd = null
    * set upsert_price_info_payload.rstSlsCd = null
    * set upsert_price_info_payload.fsaFl = null
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "null"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 29.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    Examples:
      | api-event-call                     | type-of-event                   | upc             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "9988774593009" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "9988774593010" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "9988774593011" |
