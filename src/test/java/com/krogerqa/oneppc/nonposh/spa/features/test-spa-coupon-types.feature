Feature: spa_net_value_create coupon type variation tests

  Background:
    * def default_expiration_ts = "9999-12-31T00:00:00Z"
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  @regression
  Scenario: spa_net_value_create events for item with Cents Off offer (coupon type C)
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | cpurCentsOff  |
      | 'DELETE_PRICE_INFO'           | '0001141055011' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055011' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041011' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055011' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041011' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '0'           | 1             | '0'           | 'C'            | '1.50'        |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0001141055011'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 9.99          | 1             | '0010000041011' | '41011'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def spa_epc_netvalue_create = payloads_array[5]

    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def type = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_create.jsonPayload.linkCode
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # Cents Off (C): epc_promo_price_amt = epc_regular_price_amt - cents_off_amt
    # display_template_txt and epc_loyalty_flg computed by validator from linked_offer_details_lkp_row
    * def expected_store_price =
      """
      {
      store_prices_row             : #(store_prices_row),
      linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
      upc                          : #(upc),
      type                         : #(type),
      spa_effective_date           : #(actual_spa_effective_date),
      epc_regular_price            : #(regularPrice),
      epc_regular_nfor             : #(regularNfor),
      regular_price                : #(regularPrice),
      regular_nfor                 : #(regularNfor),
      regular_effective_ts         : #(actual_spa_effective_date),
      regular_expiration_ts        : #(default_expiration_ts),
      unit_factor_amt              : 'null',
      unit_size_cd                 : 'null',
      unit_per_cd                  : 'null',
      unit_of_measure              : 'null',
      upc_type                     : 'null',
      recall_flg                   : 'null',
      epc_linked_offer_cd          : #(actual_link_code),
      linked_offer_cd              : #(actual_link_code),
      sell_by                      : 'Unit',
      order_by                     : 'Unit',
      avg_weight                   : 'null',
      label_cd                     : 'null',
      reference_price_amt          : 'null',
      posh_promo_qty_limit         : 'null',
      operator_id                  : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Teardown test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create events for item with BOGO offer (coupon type B, nFor=2, display template BOGO-1)
    # cpurBuyxGet1=1 → rawNFor = buyQty+1 = 2 → nForInt=2 → display template = 'BOGO-1'
    # epc_promo_price_amt is set to epc_regular_price_amt by the service for BOGO
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | cpurBuyxGet1  |
      | 'DELETE_PRICE_INFO'           | '0001141055012' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055012' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041012' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055012' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041012' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '0'           | 1             | '0'           | 'B'            | 1             |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0001141055012'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 11.99         | 1             | '0010000041012' | '41012'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def spa_epc_netvalue_create = payloads_array[5]

    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def type = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_create.jsonPayload.linkCode
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # BOGO (B): epc_promo_price_amt overridden to epc_regular_price_amt by the service
    # epc_loyalty_flg='B'; display_template_txt='BOGO-1' (nForInt=2 from buyQty+1=2)
    # computed internally by validator from linked_offer_details_lkp_row
    * def expected_store_price =
      """
      {
      store_prices_row             : #(store_prices_row),
      linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
      upc                          : #(upc),
      type                         : #(type),
      spa_effective_date           : #(actual_spa_effective_date),
      epc_regular_price            : #(regularPrice),
      epc_regular_nfor             : #(regularNfor),
      regular_price                : #(regularPrice),
      regular_nfor                 : #(regularNfor),
      regular_effective_ts         : #(actual_spa_effective_date),
      regular_expiration_ts        : #(default_expiration_ts),
      unit_factor_amt              : 'null',
      unit_size_cd                 : 'null',
      unit_per_cd                  : 'null',
      unit_of_measure              : 'null',
      upc_type                     : 'null',
      recall_flg                   : 'null',
      epc_linked_offer_cd          : #(actual_link_code),
      linked_offer_cd              : #(actual_link_code),
      sell_by                      : 'Unit',
      order_by                     : 'Unit',
      avg_weight                   : 'null',
      label_cd                     : 'null',
      reference_price_amt          : 'null',
      posh_promo_qty_limit         : 'null',
      operator_id                  : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Teardown test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create events for weight-based item with Percent Off offer (coupon type P)
    # isWeightBased = (orderBy='unit' && sellBy='weight') = true
    # avg_weight not used in P/C promo price formula; validator receives avg_weight='null'
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '0001141055013' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055013' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041013' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055013' | 'weight'      | 'unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041013' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '0'           | 1             | '30'          | 'P'            |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0001141055013'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 12.99         | 1             | '0010000041013' | '41013'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def spa_epc_netvalue_create = payloads_array[5]

    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def type = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_create.jsonPayload.linkCode
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # Weight-based (orderBy=unit, sellBy=weight): avg_weight not used for P coupon promo price
    # epc_promo_price_amt = epc_regular_price_amt * (1 - pct_off_vlu/100), validated by validator
    * def expected_store_price =
      """
      {
      store_prices_row             : #(store_prices_row),
      linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
      upc                          : #(upc),
      type                         : #(type),
      spa_effective_date           : #(actual_spa_effective_date),
      epc_regular_price            : #(regularPrice),
      epc_regular_nfor             : #(regularNfor),
      regular_price                : #(regularPrice),
      regular_nfor                 : #(regularNfor),
      regular_effective_ts         : #(actual_spa_effective_date),
      regular_expiration_ts        : #(default_expiration_ts),
      unit_factor_amt              : 'null',
      unit_size_cd                 : 'null',
      unit_per_cd                  : 'null',
      unit_of_measure              : 'null',
      upc_type                     : 'null',
      recall_flg                   : 'null',
      epc_linked_offer_cd          : #(actual_link_code),
      linked_offer_cd              : #(actual_link_code),
      sell_by                      : 'weight',
      order_by                     : 'unit',
      avg_weight                   : 'null',
      label_cd                     : 'null',
      reference_price_amt          : 'null',
      posh_promo_qty_limit         : 'null',
      operator_id                  : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Teardown test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create events for weight-based item with Cents Off offer (coupon type C)
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | cpurCentsOff  |
      | 'DELETE_PRICE_INFO'           | '0001141055014' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055014' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041014' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055014' | 'weight'      | 'unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041014' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '0'           | 1             | '0'           | 'C'            | '2.00'        |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0001141055014'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 8.99          | 1             | '0010000041014' | '41014'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def spa_epc_netvalue_create = payloads_array[5]

    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def type = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_create.jsonPayload.linkCode
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # Weight-based (orderBy=unit, sellBy=weight): avg_weight not used for C coupon promo price
    # epc_promo_price_amt = epc_regular_price_amt - cents_off_amt, validated by validator
    * def expected_store_price =
      """
      {
      store_prices_row             : #(store_prices_row),
      linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
      upc                          : #(upc),
      type                         : #(type),
      spa_effective_date           : #(actual_spa_effective_date),
      epc_regular_price            : #(regularPrice),
      epc_regular_nfor             : #(regularNfor),
      regular_price                : #(regularPrice),
      regular_nfor                 : #(regularNfor),
      regular_effective_ts         : #(actual_spa_effective_date),
      regular_expiration_ts        : #(default_expiration_ts),
      unit_factor_amt              : 'null',
      unit_size_cd                 : 'null',
      unit_per_cd                  : 'null',
      unit_of_measure              : 'null',
      upc_type                     : 'null',
      recall_flg                   : 'null',
      epc_linked_offer_cd          : #(actual_link_code),
      linked_offer_cd              : #(actual_link_code),
      sell_by                      : 'weight',
      order_by                     : 'unit',
      avg_weight                   : 'null',
      label_cd                     : 'null',
      reference_price_amt          : 'null',
      posh_promo_qty_limit         : 'null',
      operator_id                  : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Teardown test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create events for weight-based item with BOGO offer (coupon type B)
    # isWeightBased=true; BOGO: epc_promo_price_amt overridden to epc_regular_price_amt by service
    # avg_weight is not used regardless — service overrides the promo price for BOGO
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | cpurBuyxGet1  |
      | 'DELETE_PRICE_INFO'           | '0001141055015' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055015' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041015' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055015' | 'weight'      | 'unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000041015' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '0'           | 1             | '0'           | 'B'            | 1             |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0001141055015'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 14.49         | 1             | '0010000041015' | '41015'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def spa_epc_netvalue_create = payloads_array[5]

    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def type = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_create.jsonPayload.linkCode
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # Weight BOGO: epc_promo_price_amt = epc_regular_price_amt (service override, avg_weight not used)
    # display_template_txt='BOGO-1' (nForInt=2); epc_loyalty_flg='B'
    # All computed internally by validator from linked_offer_details_lkp_row
    * def expected_store_price =
      """
      {
      store_prices_row             : #(store_prices_row),
      linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
      upc                          : #(upc),
      type                         : #(type),
      spa_effective_date           : #(actual_spa_effective_date),
      epc_regular_price            : #(regularPrice),
      epc_regular_nfor             : #(regularNfor),
      regular_price                : #(regularPrice),
      regular_nfor                 : #(regularNfor),
      regular_effective_ts         : #(actual_spa_effective_date),
      regular_expiration_ts        : #(default_expiration_ts),
      unit_factor_amt              : 'null',
      unit_size_cd                 : 'null',
      unit_per_cd                  : 'null',
      unit_of_measure              : 'null',
      upc_type                     : 'null',
      recall_flg                   : 'null',
      epc_linked_offer_cd          : #(actual_link_code),
      linked_offer_cd              : #(actual_link_code),
      sell_by                      : 'weight',
      order_by                     : 'unit',
      avg_weight                   : 'null',
      label_cd                     : 'null',
      reference_price_amt          : 'null',
      posh_promo_qty_limit         : 'null',
      operator_id                  : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Teardown test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })
