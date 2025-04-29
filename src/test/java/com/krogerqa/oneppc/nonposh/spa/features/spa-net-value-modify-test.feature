Feature: SPA_EPC_NETVALUE_MODIFY events

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                     | division | store   | price         | quantity      | linkCode        | promoCode     | timestamp                  | regularPrice  | regularNFor   | referencePriceAmt | effDate       |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 9.99          | 1             | ''              | ''            | '2025-01-14T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 11.19         | 2             | ''              | '31961'       | '2025-01-13T10:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 8.99          | 2             | '0010000031961' | '31961'       | '2025-01-13T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'UPSERT_PRICE_INFO'       | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '2025-01-09T10:50:59.215Z' | 12.10         | 1             | 11.50             | '01/14/2025'  |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 9.39          | 1             | '0010000016102' | '16102'       | '2025-01-14T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'UPSERT_PRICE_INFO'       | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '2025-01-09T10:50:59.215Z' | 10.10         | 1             | 11.90             | '01/14/2025'  |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 5.99          | 1             | '0010000016104' | '16104'       | '2025-01-14T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

    #Read and mock the test payload
    * table events
      | event                         | cpurKma | cpurDiv | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty | cpurCentsOff  | cpurPcntItems | cpurBuyxGet1  | cpurCouponType |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000031961' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '8.99'        | 2          | '#notpresent' | '#notpresent' | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000016102' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '9.39'        | 1          | '#notpresent' | '#notpresent' | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000016104' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '5.99'        | 1          | '#notpresent' | '#notpresent' | '#notpresent' | 'N'            |

    * def loud_payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @smoke @regression
  Scenario: spa_net_value_modify events for item on regular retail when prices does not exists
    #Define initial Data
    * def upc = "0004980002399"
    * payloads_array[0].jsonPayload.itemId[0] = upc
    * def division = payloads_array[0].jsonPayload.division
    * def store = payloads_array[0].jsonPayload.store
    * def type = payloads_array[0].type
    * def regularNfor = payloads_array[0].jsonPayload.quantity
    * def regularPrice = payloads_array[0].jsonPayload.price
    * def expectedTag = "WhiteTag"
    * def expectedSource = "NGPP.PPCREALTIMEPRICE"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[0].jsonPayload.timestamp

    Given karate.log(payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[0])

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_MODIFY"}).store_prices_row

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

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: spa_net_value_modify events over a spa_net_value_create item on regular retail
    #Define initial Data
    * def upc = "0001111012013"
    * payloads_array[1].jsonPayload.itemId[0] = upc
    * def division = payloads_array[1].jsonPayload.division
    * def store = payloads_array[1].jsonPayload.store
    * def type = payloads_array[1].type
    * def regularNfor = payloads_array[1].jsonPayload.quantity
    * def regularPrice = payloads_array[1].jsonPayload.price
    * def expectedTag = "WhiteTag"
    * def expectedSource = "NGPP.PPCREALTIMEPRICE"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[1].jsonPayload.timestamp
    * def actual_link_code = payloads_array[2].jsonPayload.linkCode

    Given karate.log(payloads_array[1])
    And karate.log(loud_payloads_array[0])
    And karate.log(payloads_array[2])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Get unit_of_measure
    And def unit_of_measure = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_unit_of_measure_from_item_attribute', {"item_id": upc}).unit_of_measure

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[0])

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[1])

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
    And match store_prices_row.unit_of_measure == unit_of_measure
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

    * payloads_array[2].jsonPayload.itemId[0] = upc
    * def division = payloads_array[2].jsonPayload.division
    * def store = payloads_array[2].jsonPayload.store
    * def type = payloads_array[2].type
    * def regularNfor = payloads_array[2].jsonPayload.quantity
    * def regularPrice = payloads_array[2].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "NGPP.PPCREALTIMEPRICE"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[2].jsonPayload.timestamp

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[2])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_MODIFY"}).store_prices_row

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
    And match store_prices_row.epc_promo_nfor_cnt == 2
    And match store_prices_row.epc_promo_price_amt == 8.99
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
    And match store_prices_row.get_qty == 1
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
  Scenario: spa_net_value_modify events over a upsert_price_info item on regular retail
    * def upc = "0008580513424"
    * payloads_array[4].jsonPayload.itemId[0] = upc
    * payloads_array[3].upc = upc
    * payloads_array[3].labelCode = ""
    * def type = payloads_array[3].eventHeader.type
    * def division = payloads_array[4].jsonPayload.division
    * def store = payloads_array[4].jsonPayload.store
    * def expectedSource = "NGPP.PPCREALTIMEPRICE"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[4].jsonPayload.timestamp
    * def effective_date = parser.parseDate(payloads_array[3].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def actual_link_code = payloads_array[4].jsonPayload.linkCode

    Given karate.log(payloads_array[3])
    And karate.log(loud_payloads_array[1])
    And karate.log(payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[1])

    #Produce UPSERT_PRICE_INFO
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[3])

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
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
    And match store_prices_row.regular_equalized_price_amt == 12.1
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
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd ==  payloads_array[3].untOvdCd
    And match store_prices_row.unit_size_cd ==  payloads_array[3].untPrcSizeCd
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg ==  payloads_array[3].wicFl

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    * def type = payloads_array[4].type
    * def regularNfor = payloads_array[4].jsonPayload.quantity
    * def regularPrice = payloads_array[4].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "NGPP.PPCREALTIMEPRICE"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[4].jsonPayload.timestamp

    #Produce SPA_EPC_NETVALUE_MODIFY in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[4])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_MODIFY"}).store_prices_row

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty == null ? 'null' : linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "S"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == 9.39
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == regularNfor
    And match store_prices_row.epc_promo_price_amt == 9.39
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 9.39
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd ==  payloads_array[3].depPluNo
    And match store_prices_row.fsa_flg == payloads_array[3].fsaFl
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == ""
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.price_required_flg ==  payloads_array[3].prcReqFl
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
    And match store_prices_row.quantity_required_flg == "N"
    And match store_prices_row.real_time_price_adjustment_effective_ts == actual_spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == defaultExpTs
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.reference_price_amt == payloads_array[3].referencePriceAmt
    And match store_prices_row.regular_effective_ts == "2025-01-14T00:00:00Z"
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == 12.1
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt ==  payloads_array[3].regularNFor
    And match store_prices_row.regular_price_amt ==  payloads_array[3].regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd ==  payloads_array[3].rstSlsCd
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expectedSource
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt ==  payloads_array[3].untFtrAm
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd ==  payloads_array[3].untOvdCd
    And match store_prices_row.unit_size_cd ==  payloads_array[3].untPrcSizeCd
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg ==  payloads_array[3].wicFl

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: spa_net_value_modify events over a Two Tier Item should remove TwoTier fields
    * def upc = "1416202500000"
    * payloads_array[6].jsonPayload.itemId[0] = upc
    * payloads_array[5].upc = upc
    * payloads_array[5].labelCode = "TWTR"
    * payloads_array[5].twoTierEligibleFlag = "Y"
    * def type = payloads_array[5].eventHeader.type
    * def division = payloads_array[6].jsonPayload.division
    * def store = payloads_array[6].jsonPayload.store
    * def expectedSource = "NGPP.PPCREALTIMEPRICE"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[6].jsonPayload.timestamp
    * def effective_date = parser.parseDate(payloads_array[5].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def actual_link_code = payloads_array[6].jsonPayload.linkCode

    Given karate.log(payloads_array[5])
    And karate.log(loud_payloads_array[2])
    And karate.log(payloads_array[6])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce UPSERT_PRICE_INFO
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[5])

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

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
    And match store_prices_row.display_template_txt == "PriceDrop"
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
    And match store_prices_row.fee_links_cd ==  payloads_array[5].depPluNo
    And match store_prices_row.fsa_flg == payloads_array[5].fsaFl
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd ==  payloads_array[5].labelCode
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg ==  "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg ==  payloads_array[5].prcReqFl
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
    And match store_prices_row.reference_price_amt == payloads_array[5].referencePriceAmt
    And match store_prices_row.reference_nfor_cnt == payloads_array[5].referenceNFor
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 10.1
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt ==  payloads_array[5].regularNFor
    And match store_prices_row.regular_price_amt ==  payloads_array[5].regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd ==  payloads_array[5].rstSlsCd
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt ==  payloads_array[5].untFtrAm
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd ==  payloads_array[5].untOvdCd
    And match store_prices_row.unit_size_cd ==  payloads_array[5].untPrcSizeCd
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg ==  payloads_array[5].wicFl

    * def type = payloads_array[6].type
    * def regularNfor = payloads_array[6].jsonPayload.quantity
    * def regularPrice = payloads_array[6].jsonPayload.price
    * def expectedTag = "YellowTag"
    * def expectedSource = "NGPP.PPCREALTIMEPRICE"
    * def defaultExpTs = "9999-12-31T00:00:00Z"
    * def actual_spa_effective_date = payloads_array[6].jsonPayload.timestamp

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[2])

    #Produce SPA_EPC_NETVALUE_MODIFY in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[6])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_MODIFY"}).store_prices_row

    #Validate store_prices record in table
    Then match store_prices_row.item_id == upc
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty == null ? 'null' : linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.electronic_article_surveillance_cd == "S"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == expectedTag
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == 5.99
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == regularNfor
    And match store_prices_row.epc_promo_price_amt == 5.99
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 5.99
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regularNfor
    And match store_prices_row.epc_regular_price_amt == regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.two_tier_eligible_flag == "null"

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp and onPrem
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-op-event.feature', {"upc": upc, "division": division, "store": store})