Feature: non posh consumer

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                     | division | store   | price         | quantity      | linkCode        | promoCode     | timestamp                  | regularPrice  | regularNFor   | referencePriceAmt | effDate       |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 7.99          | 1             | ''              | ''            | '2025-01-07T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 10.19         | 1             | '0010000031960' | '31960'       | '2025-01-08T10:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 10.89         | 1             | '0010000012401' | '12401'       | '2025-01-09T10:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'UPSERT_PRICE_INFO'       | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '2025-01-09T10:50:59.215Z' | 19.10         | 2             | 15.00             | '01/10/2025'  |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 7.00          | 1             | '0010000012402' | '12402'       | '2025-01-09T10:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 15.00         | 1             | ''              | ''            | '2025-01-09T10:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 19.00         | 1             | '0010000031970' | '31970'       | '2025-01-09T10:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

    #Read and mock the test payload
    * table events
      | event                         | cpurKma | cpurDiv | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCentsOff  | cpurPcntItems | cpurBuyxGet1  | cpurCouponType |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000031960' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '0'           | 1             | '#notpresent' | '60'          | '#notpresent' | 'P'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000012401' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '5.99'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000012402' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '5.99'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000031970' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '5.7'         | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |

    * def loud_payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @maintenance
  Scenario: spa_net_value_create events for item on regular retail
    #Define initial Data
    * def upc = "1117771126750"
    * payloads_array[0].jsonPayload.itemId[0] = upc
    * def division = payloads_array[0].jsonPayload.division
    * def store = payloads_array[0].jsonPayload.store
    * def type = payloads_array[0].type
    * def regularNfor = payloads_array[0].jsonPayload.quantity
    * def regularPrice = payloads_array[0].jsonPayload.price
    * def expectedTag = "WhiteTag"
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[0].jsonPayload.timestamp

    Given karate.log(payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

     #Cleaning out the existing data with delete_price_info in desp
     * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[0])

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == "null"
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "null"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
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
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == defaultExpTs
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "null"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == "null"
    And match store_prices_row.loyalty_flg == "null"
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == "null"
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
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == "null"
    And match store_prices_row.reduced_qty_cnt == "null"
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == defaultExpTs
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})

  @regression1
  Scenario: spa_net_value_create events for item on with Percent Off Promotion and with an operator id
    * def upc = "1238771126751"
    * payloads_array[1].jsonPayload.itemId[0] = upc
    * def division = payloads_array[1].jsonPayload.division
    * def store = payloads_array[1].jsonPayload.store
    * def type = payloads_array[1].type
    * def regularNfor = payloads_array[1].jsonPayload.quantity
    * def regularPrice = payloads_array[1].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[1].jsonPayload.timestamp
    * def actual_link_code = payloads_array[1].jsonPayload.linkCode
    * def operatorId = "dou1985"
    * payloads_array[1].jsonPayload.operatorId = operatorId

    Given karate.log(payloads_array[1])
    And karate.log(loud_payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[0])

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[1])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "null"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == regularNfor
    And match store_prices_row.epc_promo_price_amt == 4.07
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == defaultExpTs
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == actual_link_code
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "null"
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == defaultExpTs
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"
    And match store_prices_row.operator_id == "dou1985"

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})

  @regression1
  Scenario: spa_net_value_create events for item on with Percent Off Promotion and operator id as null
    * def upc = "1238771126757"
    * payloads_array[1].jsonPayload.itemId[0] = upc
    * def division = payloads_array[1].jsonPayload.division
    * def store = payloads_array[1].jsonPayload.store
    * def type = payloads_array[1].type
    * def regularNfor = payloads_array[1].jsonPayload.quantity
    * def regularPrice = payloads_array[1].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[1].jsonPayload.timestamp
    * def actual_link_code = payloads_array[1].jsonPayload.linkCode
    * def operatorId = null
    * payloads_array[1].jsonPayload.operatorId = operatorId

    Given karate.log(payloads_array[1])
    And karate.log(loud_payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[0])

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[1])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "null"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == regularNfor
    And match store_prices_row.epc_promo_price_amt == 4.07
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == defaultExpTs
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == actual_link_code
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "null"
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == defaultExpTs
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"
    And match store_prices_row.operator_id == "null"

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})

  @maintenance
  Scenario: spa_net_value_create events for item on with NetValue Promotion
    * def upc = "0063050958518"
    * payloads_array[2].jsonPayload.itemId[0] = upc
    * def division = payloads_array[2].jsonPayload.division
    * def store = payloads_array[2].jsonPayload.store
    * def type = payloads_array[2].type
    * def regularNfor = payloads_array[2].jsonPayload.quantity
    * def regularPrice = payloads_array[2].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[2].jsonPayload.timestamp
    * def actual_link_code = payloads_array[2].jsonPayload.linkCode

    Given karate.log(payloads_array[2])
    And karate.log(loud_payloads_array[1])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[1])

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[2])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "null"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == regularNfor
    And match store_prices_row.epc_promo_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == defaultExpTs
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == actual_link_code
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "null"
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == defaultExpTs
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == "EA"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: spa_net_value_create events over a upsert_price_info for item on regular retail
    * def upc = "0002743403993"
    * payloads_array[4].jsonPayload.itemId[0] = upc
    * payloads_array[3].upc = upc
    * def division = payloads_array[4].jsonPayload.division
    * def store = payloads_array[4].jsonPayload.store
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[4].jsonPayload.timestamp
    * def effective_date = parser.parseDate(payloads_array[3].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def actual_link_code = payloads_array[4].jsonPayload.linkCode

    Given karate.log(loud_payloads_array[2])
    And karate.log(payloads_array[3])
    And karate.log(payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[2])

    #Produce UPSERT_PRICE_INFO
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[3])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "STORE_PRICE_UPDATE_EVENT"}).store_prices_row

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
    And match store_prices_row.electronic_article_surveillance_cd == "S"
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
    And match store_prices_row.fee_links_cd ==  payloads_array[3].depPluNo
    And match store_prices_row.fsa_flg == payloads_array[3].fsaFl
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd ==  payloads_array[3].labelCode
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg ==  "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg ==  payloads_array[3].prcReqFl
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
    And match store_prices_row.real_time_price_adjustment_effective_ts == defaultExpTs
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == payloads_array[3].referencePriceAmt
    And match store_prices_row.reference_nfor_cnt == payloads_array[3].referenceNFor
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 9.55
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt ==  payloads_array[3].regularNFor
    And match store_prices_row.regular_price_amt ==  payloads_array[3].regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd ==  payloads_array[3].rstSlsCd
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt ==  payloads_array[3].untFtrAm
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd ==  payloads_array[3].untOvdCd
    And match store_prices_row.unit_size_cd ==  payloads_array[3].untPrcSizeCd
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg ==  payloads_array[3].wicFl

    * def type = payloads_array[4].type
    * def regularNfor = payloads_array[4].jsonPayload.quantity
    * def regularPrice = payloads_array[4].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[4].jsonPayload.timestamp

    And karate.log(payloads_array[4])

    #Produce SPA_EPC_NETVALUE_CREATE in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[4])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "null"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == regularNfor
    And match store_prices_row.epc_promo_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == defaultExpTs
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == actual_link_code
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "null"
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == defaultExpTs
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == unit_of_measure
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: spa_net_value_create events Promo retail over a spa_net_value_create a regular retail get updated
    #Define initial Data
    * def upc = "0067667000107"
    * payloads_array[5].jsonPayload.itemId[0] = upc
    * def division = payloads_array[5].jsonPayload.division
    * def store = payloads_array[5].jsonPayload.store
    * def type = payloads_array[5].type
    * def regularNfor = payloads_array[5].jsonPayload.quantity
    * def regularPrice = payloads_array[5].jsonPayload.price
    * def expectedTag = "WhiteTag"
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[5].jsonPayload.timestamp

    Given karate.log(payloads_array[5])
    And karate.log(loud_payloads_array[3])
    And karate.log(payloads_array[6])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[3])

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[5])

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == "null"
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "null"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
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
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == defaultExpTs
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "null"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == "null"
    And match store_prices_row.loyalty_flg == "null"
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == "null"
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
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == "null"
    And match store_prices_row.reduced_qty_cnt == "null"
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == defaultExpTs
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == "OZ"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"

    * payloads_array[6].jsonPayload.itemId[0] = upc
    * def type = payloads_array[6].type
    * def regularNfor = payloads_array[6].jsonPayload.quantity
    * def regularPrice = payloads_array[6].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "ngpp-ppcrealtimeprice"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[6].jsonPayload.timestamp
    * def actual_link_code = payloads_array[6].jsonPayload.linkCode
    And karate.log(payloads_array[6])

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[6])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "null"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == regularNfor
    And match store_prices_row.epc_promo_price_amt == 5.7
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == defaultExpTs
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == actual_link_code
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "null"
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == defaultExpTs
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == "OZ"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})