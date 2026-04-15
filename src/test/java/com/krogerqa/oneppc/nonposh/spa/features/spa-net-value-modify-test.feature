Feature: SPA_EPC_NETVALUE_MODIFY events

  Background:
    * def expected_source = "ngpp-ppcrealtimeprice"
    * def default_expiration_ts = "9999-12-31T00:00:00Z"
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @regression
  Scenario: spa_net_value_modify events for item on regular retail when prices does not exists
    #Define initial Data
    * table events
      | event                     | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode      | promoCode     | timestamp                                       |
      | 'DELETE_PRICE_INFO'       | '0004980002399' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                   |
      | 'DELETE_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0004980002399' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                   |
      | 'UPSERT_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0004980002399' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                   |
      | 'SPA_EPC_NETVALUE_MODIFY' | '#notpresent'   | '00383'       | ['0004980002399'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 9.99          | 1             | ''            | ''            | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def spa_epc_netvalue_modify = payloads_array[3]

    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def type = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_modify.jsonPayload.timestamp

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, upsert_item_attr] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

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
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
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
    And match store_prices_row.epc_regular_expiration_ts == default_expiration_ts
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
    And match store_prices_row.real_time_price_adjustment_expiration_ts == default_expiration_ts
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
    And match store_prices_row.regular_expiration_ts == default_expiration_ts
    And match store_prices_row.regular_nfor_cnt == regularNfor
    And match store_prices_row.regular_price_amt == regularPrice
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expected_source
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
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr] })

  @regression
  Scenario: spa_net_value_modify events over a spa_net_value_create item on regular retail
    #Define initial Data
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '0001111012013' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001111012013' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000031961' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001111012013' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0001111012013'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 9.99          | 1             | ''              | ''            | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000031961' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '8.99'        | 2             | '0'           | 'N'            |
      | 'SPA_EPC_NETVALUE_MODIFY'     | '#notpresent'   | '00383'       | ['0001111012013'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 11.19         | 2             | '0010000031961' | '31961'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def spa_epc_netvalue_create = payloads_array[4]
    * def upsert_linked_offer = payloads_array[5]
    * def spa_epc_netvalue_modify = payloads_array[6]

    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def type = spa_epc_netvalue_modify.type
    * def modify_regular_nfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def modify_regular_price = spa_epc_netvalue_modify.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_modify.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def create_regular_nfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def create_regular_price = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, upsert_item_attr, delete_linked_offer, upsert_linked_offer, spa_epc_netvalue_create] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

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
    And match store_prices_row.epc_display_template_txt == "YellowTag"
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
    And match store_prices_row.epc_regular_expiration_ts == default_expiration_ts
    And match store_prices_row.epc_regular_nfor_cnt == modify_regular_nfor
    And match store_prices_row.epc_regular_price_amt == modify_regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == 1
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == "null"
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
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
    And match store_prices_row.real_time_price_adjustment_expiration_ts == default_expiration_ts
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
    And match store_prices_row.regular_expiration_ts == default_expiration_ts
    And match store_prices_row.regular_nfor_cnt == create_regular_nfor
    And match store_prices_row.regular_price_amt == create_regular_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expected_source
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
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_modify events over a upsert_price_info item on regular retail
    * table events
      | event                         | division      | store         | price         | quantity      | linkCode        | promoCode     | timestamp                                            | regularPrice  | regularNFor   | referencePriceAmt | effDate                           | upc             | itemId            | item_id         | sell_by       | order_by      | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | itemIds       |
      | 'DELETE_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '0008580513424' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '0008580513424' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016102' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '0008580513424' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | 12.10         | 1             | 11.50             | parser.getDate("MM/dd/yyyy", -20) | '0008580513424' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | parser.getDate("yyyy-MM-dd", -15)                    | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016102' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '9.39'        | 1             | '0'           | 'N'            | '#notpresent' |
      | 'SPA_EPC_NETVALUE_MODIFY'     | '014'         | '00383'       | 9.39          | 1             | '0010000016102' | '16102'       | parser.getDate("yyyy-MM-dd", -10) + 'T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | ['0008580513424'] | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_price_info = payloads_array[4]
    * def upsert_linked_offer = payloads_array[5]
    * def spa_epc_netvalue_modify = payloads_array[6]

    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def type = spa_epc_netvalue_modify.type
    * def pos_regular_nfor = upsert_price_info.regularNFor
    * def pos_regular_price = upsert_price_info.regularPrice
    * def spa_regular_nfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def spa_regular_price = spa_epc_netvalue_modify.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_modify.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_price_info, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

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
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.epc_promo_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == spa_regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == spa_regular_nfor
    And match store_prices_row.epc_regular_price_amt == spa_regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.fee_links_cd ==  upsert_price_info.depPluNo
    And match store_prices_row.fsa_flg == upsert_price_info.fsaFl
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.price_required_flg == upsert_price_info.prcReqFl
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
    And match store_prices_row.real_time_price_adjustment_expiration_ts == default_expiration_ts
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.reference_price_amt == upsert_price_info.referencePriceAmt
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_equalized_price_amt == pos_regular_price
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == pos_regular_nfor
    And match store_prices_row.regular_price_amt == pos_regular_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == upsert_price_info.rstSlsCd
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == expected_source
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt ==  upsert_price_info.untFtrAm
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd ==  upsert_price_info.untOvdCd
    And match store_prices_row.unit_size_cd ==  upsert_price_info.untPrcSizeCd
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == upsert_price_info.wicFl

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression1
  Scenario: spa_net_value_modify events over a Two Tier Item should remove TwoTier fields
    * table events
      | event                         | division      | store         | price         | quantity      | linkCode        | promoCode     | timestamp                                            | regularPrice  | regularNFor   | referencePriceAmt | effDate                           | upc             | itemId            | item_id         | sell_by       | order_by      | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | labelCode     | twoTierEligibleFlag |
      | 'DELETE_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '1416202500000' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'DELETE_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '1416202500000' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'LINKED_OFFER_DELETE_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016104' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '1416202500000' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'UPSERT_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | 10.10         | 1             | 11.90             | parser.getDate("MM/dd/yyyy", -20) | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | 'TWTR'        | 'Y'                 |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | parser.getDate("yyyy-MM-dd", -15)                    | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016104' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.99'        | 1             | '0'           | 'N'            | '#notpresent' | '#notpresent'       |
      | 'SPA_EPC_NETVALUE_MODIFY'     | '014'         | '00383'       | 5.99          | 1             | '0010000016104' | '16104'       | parser.getDate("yyyy-MM-dd", -10) + 'T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | ['1416202500000'] | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_price_info = payloads_array[4]
    * def upsert_linked_offer = payloads_array[5]
    * def spa_epc_netvalue_modify = payloads_array[6]

    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def type = spa_epc_netvalue_modify.type
    * def pos_regular_nfor = upsert_price_info.regularNFor
    * def pos_regular_price = upsert_price_info.regularPrice
    * def spa_regular_nfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def spa_regular_price = spa_epc_netvalue_modify.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_modify.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_price_info, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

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
    And match store_prices_row.epc_display_template_txt == "YellowTag"
    And match store_prices_row.epc_linked_offer_cd == actual_link_code
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_promo_equalized_price_amt == slinked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_nfor_cnt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.epc_promo_price_amt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == actual_spa_effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == spa_regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == spa_regular_nfor
    And match store_prices_row.epc_regular_price_amt == spa_regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.two_tier_eligible_flag == "null"

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })