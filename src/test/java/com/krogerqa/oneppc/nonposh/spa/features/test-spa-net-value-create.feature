Feature: spa_net_value_create event tests

  Background:
    * def default_expiration_ts = "9999-12-31T00:00:00Z"
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  @regression
  Scenario: spa_net_value_create events for item on regular retail
    * table events
      | event                     | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode      | promoCode     | timestamp                                       |
      | 'DELETE_PRICE_INFO'       | '1117771126750' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                   |
      | 'DELETE_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '1117771126750' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                   |
      | 'UPSERT_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '1117771126750' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                   |
      | 'SPA_EPC_NETVALUE_CREATE' | '#notpresent'   | '00383'       | ['1117771126750'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 7.99          | 1             | ''            | ''            | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def spa_epc_netvalue_create = payloads_array[3]

    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def type = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, upsert_item_attr] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    * def expected_store_price =
      """
      {
      store_prices_row      : #(store_prices_row),
      upc                   : #(upc),
      type                  : #(type),
      spa_effective_date    : #(actual_spa_effective_date),
      epc_regular_price     : #(regularPrice),
      epc_regular_nfor      : #(regularNfor),
      regular_price         : #(regularPrice),
      regular_nfor          : #(regularNfor),
      regular_effective_ts  : #(actual_spa_effective_date),
      regular_expiration_ts : #(default_expiration_ts),
      unit_factor_amt       : 'null',
      unit_size_cd          : 'null',
      unit_per_cd           : 'null',
      unit_of_measure       : 'null',
      upc_type              : 'null',
      recall_flg            : 'null',
      operator_id           : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_no_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr] })

  @regression
  Scenario: spa_net_value_create events for item on with Percent Off Promotion
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '1238771126751' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '1238771126751' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000031961' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '1238771126751' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000031961' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '0'           | 1             | '60'          | 'P'            |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['1238771126751'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 10.19         | 1             | '0010000031961' | '31961'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |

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

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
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

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create events for item on with NetValue Promotion
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '0063050958518' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0063050958518' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012401' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0063050958518' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012401' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.99'        | 1             | '0'           | 'N'            |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0063050958518'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 10.89         | 1             | '0010000012401' | '12401'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |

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

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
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

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create events over a upsert_price_info for item on regular retail
    * table events
      | event                         | upc              | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | regularPrice  | regularNFor   | referencePriceAmt | effDate                      |
      | 'DELETE_PRICE_INFO'           | '0002743403993'  | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '0002743403993' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012402' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '0002743403993' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO'           | '0002743403993'  | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | 19.10         | 2             | 15.00             | parser.getDate("MM/dd/yyyy") |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012402' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.99'        | 1             | '0'           | 'N'            | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'    | '00383'       | ['0002743403993'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 7.00          | 1             | '0010000012402' | '12402'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_price_info = payloads_array[4]
    * def upsert_linked_offer = payloads_array[5]
    * def spa_epc_netvalue_create = payloads_array[6]

    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def type = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_create.jsonPayload.linkCode
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_price_info, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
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
      upc_type                     : 'BASE',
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

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create with promo retail over a spa_net_value_create with regular retail
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | regularPrice  | regularNFor   | referencePriceAmt | effDate       |
      | 'DELETE_PRICE_INFO'           | '0067667000107' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0067667000107' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000031970' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0067667000107' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0067667000107'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 15.00         | 1             | ''              | ''            | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000031970' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.7'         | 1             | '0'           | 'N'            | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0067667000107'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 19.00         | 1             | '0010000031970' | '31970'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def spa_epc_netvalue_create_retail = payloads_array[4]
    * def upsert_linked_offer = payloads_array[5]
    * def spa_epc_netvalue_create_promo = payloads_array[6]

    * def upc = spa_epc_netvalue_create_promo.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create_promo.jsonPayload.division
    * def store = spa_epc_netvalue_create_promo.jsonPayload.store
    * def type = spa_epc_netvalue_create_promo.type
    * def regularNfor = spa_epc_netvalue_create_promo.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create_promo.jsonPayload.price
    * def actual_spa_effective_date = spa_epc_netvalue_create_promo.jsonPayload.timestamp
    * def actual_link_code = spa_epc_netvalue_create_promo.jsonPayload.linkCode
    * def operator_id_val = spa_epc_netvalue_create_promo.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, spa_epc_netvalue_create_retail, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create_promo)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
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
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type, "YellowTag"]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_create events with 5 digits coupon code
    * table events
      | event                         | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode        | promoCode     | timestamp                                       | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '0063050958519' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0063050958519' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012403' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0063050958519' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012403' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.99'        | 1             | '0'           | 'N'            |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'   | '00383'       | ['0063050958519'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 10.89         | 1             | '12403'         | '12403'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |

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
    * def actual_link_code = '00100000' + spa_epc_netvalue_create.jsonPayload.linkCode
    * def five_digits_link_code = spa_epc_netvalue_create.jsonPayload.linkCode
    * def operator_id_val = spa_epc_netvalue_create.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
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
    epc_linked_offer_cd          : #(five_digits_link_code),
    linked_offer_cd              : #(five_digits_link_code),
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

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })