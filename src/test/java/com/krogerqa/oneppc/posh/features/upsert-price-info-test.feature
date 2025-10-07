Feature: posh consumer
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')


  @maintenance
  Scenario Outline: upsert_price_info and delete_price_info events for item on regular retail
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.labelCode = 'R018'
    * set upsert_price_info_payload.regularPrice = '22.95'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 5
    Given karate.log(upsert_price_info_payload)

    * def type = upsert_price_info_payload.eventHeader.type
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    And karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Validate store_prices record in table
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
    And match store_prices_row.label_cd == "R018"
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
    And match store_prices_row.regular_price_amt == 22.95
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 5
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def store_prices_count = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_count_store_prices', {"facility_id": facility_id, "item_id": upc}).count
    And match store_prices_count == 0

    Examples:
      | api-event-call                     | type-of-event                   | upc             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "9988774593001" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "9988774593004" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "9988774593005" |

  @smoke @regression
  Scenario Outline: upsert_price_info event flow for item linked to percent off promo
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.effDate = "09/18/2024"
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '22.95'
    * set upsert_price_info_payload.promoPrice = '24.49'
    * set upsert_price_info_payload.promoEffectiveDate = "01/24/2024"
    * set upsert_price_info_payload.promoExpirationDate = "10/16/2024"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = <cpn>
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def type = upsert_price_info_payload.eventHeader.type
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    #Produce upsert_price_info in desp
    When karate.call('<api-event-call>', upsert_price_info_payload)

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    And karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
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
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == "2024-01-24"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 24.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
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
    And match store_prices_row.regular_price_amt == 22.95
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 0.0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    Examples:
      | api-event-call                     | type-of-event                   | upc             | cpn             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "0002572545882" | "0010000000001" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "0002572545883" | "0010000000006" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "0002572545884" | "0010000000007" |

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to BOGO promo and loyalty flag B
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = "0007570615100"
    * set upsert_price_info_payload.effDate = "08/07/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'B'
    * set upsert_price_info_payload.labelCode = 'CLBO'
    * set upsert_price_info_payload.regularPrice = '8.99'
    * set upsert_price_info_payload.promoPrice = '8.99'
    * set upsert_price_info_payload.promoEffectiveDate = "08/07/2024"
    * set upsert_price_info_payload.promoExpirationDate = "08/14/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000002'
    * set upsert_price_info_payload.promoNFor = 2
    * set upsert_price_info_payload.untFtrAm = 20.8
    * set upsert_price_info_payload.untPrcSizeCd = "A"
    * set upsert_price_info_payload.untOvdCd = "A"
    * set upsert_price_info_payload.easCd = null
    Given karate.log(upsert_price_info_payload)

    * def type = upsert_price_info_payload.eventHeader.type
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    #Produce upsert_price_info in desp
    When karate.call('upsert-price-info-event.feature', upsert_price_info_payload)

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    And karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "BOGO-1"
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
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "CLBO"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "B"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == effective_date
    And match store_prices_row.promo_equalized_price_amt == 21.61
    And match store_prices_row.promo_equalized_price_denomination == "CENT"
    And match store_prices_row.promo_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 2
    And match store_prices_row.promo_price_amt == 8.99
    And match store_prices_row.promo_quantity_limit_vlu == 99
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
    And match store_prices_row.regular_equalized_price_amt == 43.22
    And match store_prices_row.regular_equalized_price_denomination == "CENT"
    And match store_prices_row.regular_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 8.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 20.8
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "A"
    And match store_prices_row.unit_size_cd == "A"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

  @regression
  Scenario: upsert_price_info event flow for item linked to Cents promo and loyalty flag L
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = "0004126000324"
    * set upsert_price_info_payload.effDate = "08/26/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '3.79'
    * set upsert_price_info_payload.promoPrice = '3.29'
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.promoEffectiveDate = "08/10/2024"
    * set upsert_price_info_payload.promoExpirationDate = "09/04/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000003'
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "D"
    * set upsert_price_info_payload.easCd = null
    Given karate.log(upsert_price_info_payload)

    * def type = upsert_price_info_payload.eventHeader.type
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    #Produce upsert_price_info in desp
    When karate.call('upsert-price-info-event.feature', upsert_price_info_payload)

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    And karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})


    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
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
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 3.29
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 3.29
    And match store_prices_row.promo_quantity_limit_vlu == 99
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
    And match store_prices_row.regular_equalized_price_amt == 3.79
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 3.79
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

  @regression
  Scenario: upsert_price_info event flow for item linked to BOGO promo and loyalty flag L
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = "0003400029005"
    * set upsert_price_info_payload.effDate = "08/12/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '6.99'
    * set upsert_price_info_payload.promoPrice = '13.98'
    * set upsert_price_info_payload.promoNFor = 3
    * set upsert_price_info_payload.promoEffectiveDate = "08/07/2024"
    * set upsert_price_info_payload.promoExpirationDate = "08/14/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000004'
    * set upsert_price_info_payload.untFtrAm = 9.3
    * set upsert_price_info_payload.untPrcSizeCd = "A"
    * set upsert_price_info_payload.untOvdCd = "A"
    * set upsert_price_info_payload.easCd = null
    Given karate.log(upsert_price_info_payload)

    * def type = upsert_price_info_payload.eventHeader.type
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    #Produce upsert_price_info in desp
    When karate.call('upsert-price-info-event.feature', upsert_price_info_payload)

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    And karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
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
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 50.11
    And match store_prices_row.promo_equalized_price_denomination == "CENT"
    And match store_prices_row.promo_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 3
    And match store_prices_row.promo_price_amt == 13.98
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0.00
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 75.16
    And match store_prices_row.regular_equalized_price_denomination == "CENT"
    And match store_prices_row.regular_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 6.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 9.3
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "A"
    And match store_prices_row.unit_size_cd == "A"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to MUST BUY promo
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = "0007800001640"
    * set upsert_price_info_payload.effDate = "08/21/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'WQTY'
    * set upsert_price_info_payload.regularPrice = '2.49'
    * set upsert_price_info_payload.promoPrice = '4.0'
    * set upsert_price_info_payload.promoNFor = 2
    * set upsert_price_info_payload.promoEffectiveDate = "06/26/2024"
    * set upsert_price_info_payload.promoExpirationDate = "02/05/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000005'
    * set upsert_price_info_payload.untFtrAm = 20
    * set upsert_price_info_payload.untPrcSizeCd = "W"
    * set upsert_price_info_payload.untOvdCd = "W"
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.depPluNo = '9740'
    Given karate.log(upsert_price_info_payload)

    * def type = upsert_price_info_payload.eventHeader.type
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    #Produce upsert_price_info in desp
    When karate.call('upsert-price-info-event.feature', upsert_price_info_payload)

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    And karate.call('classpath:/com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "MustBuy"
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
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.fee_links_cd == "9740"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "WQTY"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 10.00
    And match store_prices_row.promo_equalized_price_denomination == "CENT"
    And match store_prices_row.promo_equalized_price_unit == "PER FLUID OUNCE"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 2
    And match store_prices_row.promo_price_amt == 4.0
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 12.45
    And match store_prices_row.regular_equalized_price_denomination == "CENT"
    And match store_prices_row.regular_equalized_price_unit == "PER FLUID OUNCE"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 2.49
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 20.0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "W"
    And match store_prices_row.unit_size_cd == "W"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

  @regression
  Scenario Outline: Validate record overwriten when even consumed with the same effective date
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.effDate = "08/31/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '24.99'
    * set upsert_price_info_payload.promoPrice = '12.49'
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.promoEffectiveDate = "08/31/2024"
    * set upsert_price_info_payload.promoExpirationDate = "09/12/2024"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = <cpn>
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "D"
    * set upsert_price_info_payload.easCd = null
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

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
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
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
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 12.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 12.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt ==1
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 24.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 24.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Read and mock the test payload
    * def overwrite_upsert_price_info_payload = upsert_price_info_payload
    * set overwrite_upsert_price_info_payload.regularPrice = '30.99'
    * set overwrite_upsert_price_info_payload.promoPrice = '15.49'
    * set overwrite_upsert_price_info_payload.promoNFor = 1
    And karate.log(overwrite_upsert_price_info_payload)

    * def overwritten_expiration_date = parser.parseDate(overwrite_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Produce upsert_price_info in desp
    And karate.call('<api-event-call>',  overwrite_upsert_price_info_payload)

    #Validate store_prices record in table
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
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
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 15.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == overwritten_expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 15.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 30.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 30.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    Examples:
      | api-event-call                     | type-of-event                   | upc             | cpn             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "0073468949241" | "0010000011689" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "0073468949243" | "0010000011690" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "0073468949244" | "0010000011691" |

  @regression
  Scenario Outline: Validate event for over same item but older effective date
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.effDate = "08/31/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '30.99'
    * set upsert_price_info_payload.promoPrice = '15.49'
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.promoEffectiveDate = "08/31/2024"
    * set upsert_price_info_payload.promoExpirationDate = "09/19/2024"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = <cpn>
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "D"
    * set upsert_price_info_payload.easCd = null
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})

    #Produce upsert_price_info in desp
    And karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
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
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 15.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 15.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 30.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 30.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Read and mock the test payload to overwrite the original record
    * def overwrite_upsert_price_info_payload = upsert_price_info_payload
    * set overwrite_upsert_price_info_payload.effDate = "08/31/2022"
    * set overwrite_upsert_price_info_payload.regularPrice = '14.99'
    * set overwrite_upsert_price_info_payload.promoPrice = '7.49'
    And karate.log(overwrite_upsert_price_info_payload)
    * def old_effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Produce upsert_price_info in desp
    And karate.call('<api-event-call>',  overwrite_upsert_price_info_payload)

    #Validate store_prices record in table not apply since is older than current date
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_wo_filter', {"facility_id": facility_id, "item_id": upc, "effective_date": old_effective_date_tmp}).store_prices_list
    And match store_prices_row == "[]"

    #Validate store_prices record in table
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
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
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 15.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 15.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 30.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 30.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.two_tier_eligible_flag == "N"
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_coupons_epc_lkp', {"facility_id": facility_id, "upc": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd})
    Examples:
      | api-event-call                     | type-of-event                   | upc             | cpn             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "0073468949242" | "0010000011689" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "0073468949245" | "0010000011692" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "0073468949246" | "0010000011693" |

  @regression
  Scenario Outline: upsert_price_info with TWTR label and Reference Price give PriceDrop Tag
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.labelCode = 'TWTR'
    * set upsert_price_info_payload.regularPrice = '20.95'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 1
    * set upsert_price_info_payload.referencePriceAmt = '25.99'
    * set upsert_price_info_payload.twoTierEligibleFlag = 'Y'
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def type = upsert_price_info_payload.eventHeader.type
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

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
    And match store_prices_row.display_template_txt == "PriceDrop"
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
    And match store_prices_row.label_cd == "TWTR"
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
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == 25.99
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 20.95
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def store_prices_count = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_count_store_prices', {"facility_id": facility_id, "item_id": upc}).count
    And match store_prices_count == 0

    Examples:
      | api-event-call                     | type-of-event                   | upc             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "0505202500000" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "0505202500001" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "0505202500002" |

  @regression
  Scenario Outline: upsert_price_info with TWTR label but not Reference Price does not give PriceDrop Tag
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.labelCode = 'TWTR'
    * set upsert_price_info_payload.regularPrice = '20.95'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = null
    * set upsert_price_info_payload.referencePriceAmt = null
    * set upsert_price_info_payload.twoTierEligibleFlag = null
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def type = upsert_price_info_payload.eventHeader.type
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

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
    And match store_prices_row.label_cd == "TWTR"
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
    And match store_prices_row.reference_nfor_cnt == "null"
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
    And match store_prices_row.regular_price_amt == 20.95
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.two_tier_eligible_flag == "null"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def store_prices_count = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_count_store_prices', {"facility_id": facility_id, "item_id": upc}).count
    And match store_prices_count == 0

    Examples:
      | api-event-call                     | type-of-event                   | upc             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "0506202500000" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "0506202500001" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "0506202500002" |

  @regression
  Scenario Outline: upsert_price_info with TwoTier, Validate CalculatedReferenceUnitPrice
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = <upc>
    * set upsert_price_info_payload.labelCode = 'TWTR'
    * set upsert_price_info_payload.regularPrice = '20.90'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.regularNFor = 2
    * set upsert_price_info_payload.referenceNFor = 3
    * set upsert_price_info_payload.referencePriceAmt = '24.30'
    * set upsert_price_info_payload.twoTierEligibleFlag = 'Y'
    Given karate.log(upsert_price_info_payload)

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def type = upsert_price_info_payload.eventHeader.type
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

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
    And match store_prices_row.display_template_txt == "PriceDrop"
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
    And match store_prices_row.label_cd == "TWTR"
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
    And match store_prices_row.reference_nfor_cnt == 3
    And match store_prices_row.reference_price_amt == 24.3
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 2
    And match store_prices_row.regular_price_amt == 20.9
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Fetch message from Output topic
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def store_prices_count = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_count_store_prices', {"facility_id": facility_id, "item_id": upc}).count
    And match store_prices_count == 0

    Examples:
      | api-event-call                     | type-of-event                   | upc             |
      | upsert-price-info-event.feature    | STORE_PRICE_UPDATE_EVENT        | "0710202500000" |
      | upsert-ace-immediate-event.feature | STORE_PRICE_ACE_IMMEDIATE_EVENT | "0710202500001" |
      | upsert-full-load-event.feature     | STORE_PRICE_FULL_LOAD_EVENT     | "0710202500002" |