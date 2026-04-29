Feature: spa_net_value_modify event tests

  Background:
    * def default_expiration_ts = "9999-12-31T00:00:00Z"
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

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
    * def operator_id_val = spa_epc_netvalue_modify.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, upsert_item_attr] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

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
    * def operator_id_val = spa_epc_netvalue_modify.jsonPayload.operatorId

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

    #Validate store_prices record in table
    # PATH C: MODIFY over prior SPA CREATE.
    # epc_regular_price/nfor = MODIFY event values; regular_price/nfor/effective_ts PRESERVED from prior CREATE.
    # linked_offer_cd = 'null' (prior SPA CREATE had no linked offer — MODIFY never writes this column).
    # sell_by/order_by = 'null' (prior SPA CREATE cleared them via setItemAttributesAtPriceToNull).
    * def modify_spa_effective_date = spa_epc_netvalue_modify.jsonPayload.timestamp
    * def expected_store_price =
      """
      {
      store_prices_row             : #(store_prices_row),
      linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
      upc                          : #(upc),
      type                         : #(type),
      spa_effective_date           : #(modify_spa_effective_date),
      epc_regular_price            : #(modify_regular_price),
      epc_regular_nfor             : #(modify_regular_nfor),
      regular_price                : #(create_regular_price),
      regular_nfor                 : #(create_regular_nfor),
      regular_effective_ts         : #(actual_spa_effective_date),
      regular_expiration_ts        : #(default_expiration_ts),
      unit_factor_amt              : 'null',
      unit_size_cd                 : 'null',
      unit_per_cd                  : 'null',
      unit_of_measure              : 'null',
      upc_type                     : 'null',
      recall_flg                   : 'null',
      epc_linked_offer_cd          : #(actual_link_code),
      linked_offer_cd              : 'null',
      sell_by                      : 'null',
      order_by                     : 'null',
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
  Scenario: spa_net_value_modify events over a upsert_price_info item on regular retail
    * table events
      | event                         | division      | store         | price         | quantity      | linkCode        | promoCode     | timestamp                                            | regularPrice  | regularNFor   | referencePriceAmt | effDate                           | upc             | itemId            | item_id         | sell_by       | order_by      | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | itemIds       |
      | 'DELETE_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '0008580513424' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '0008580513424' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016102' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '0008580513424' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'UPSERT_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | 12.10         | 1             | 11.50             | parser.getDate("MM/dd/yyyy", -20) | '0008580513424' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016102' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '9.39'        | 1             | '0'           | 'N'            | '#notpresent' |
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
    * def operator_id_val = spa_epc_netvalue_modify.jsonPayload.operatorId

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
    # PATH C: MODIFY over POSH record with linked offer.
    # regular_price/nfor/effective_ts/expiration_ts PRESERVED from POSH.
    # linked_offer_cd PRESERVED from POSH (empty string "" — MODIFY never writes this column).
    # No two-tier eligible flag in POSH payload → label_cd and reference_price_amt are NOT cleared.
    * def regular_effective_ts = effective_date_tmp
    * def expected_store_price =
      """
      {
      store_prices_row                    : #(store_prices_row),
      linked_offer_details_lkp_row        : #(linked_offer_details_lkp_row),
      upc                                 : #(upc),
      type                                : #(type),
      spa_effective_date                  : #(actual_spa_effective_date),
      epc_regular_price                   : #(spa_regular_price),
      epc_regular_nfor                    : #(spa_regular_nfor),
      regular_price                       : #(pos_regular_price),
      regular_nfor                        : #(pos_regular_nfor),
      regular_effective_ts                : #(regular_effective_ts),
      regular_expiration_ts               : 'null',
      unit_factor_amt                     : #(upsert_price_info.untFtrAm),
      unit_size_cd                        : #(upsert_price_info.untPrcSizeCd),
      unit_per_cd                         : #(upsert_price_info.untOvdCd),
      unit_of_measure                     : 'null',
      upc_type                            : 'BASE',
      recall_flg                          : 'null',
      epc_linked_offer_cd                 : #(actual_link_code),
      expected_linked_offer_cd            : '',
      sell_by                             : 'null',
      order_by                            : 'null',
      avg_weight                          : 'null',
      posh_promo_qty_limit                : 'null',
      two_tier_eligible_flag              : 'N',
      label_cd                            : 'R014',
      reference_price_amt                 : #(upsert_price_info.referencePriceAmt),
      reference_nfor_cnt                  : #(upsert_price_info.referenceNFor),
      display_template_txt                : 'WhiteTag',
      electronic_article_surveillance_cd  : #(upsert_price_info.easCd),
      women_infant_child_flg              : #(upsert_price_info.wicFl),
      fee_links_cd                        : #(upsert_price_info.depPluNo),
      price_required_flg                  : #(upsert_price_info.prcReqFl),
      quantity_required_flg               : #(upsert_price_info.itmReqFl),
      tare_weight_cd                      : #(upsert_price_info.newTareCd),
      restricted_sale_item_cd             : #(upsert_price_info.rstSlsCd),
      fsa_flg                             : #(upsert_price_info.fsaFl),
      operator_id                         : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_over_posh_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })

  @regression
  Scenario: spa_net_value_modify events over a Two Tier Item should remove TwoTier fields
    * table events
      | event                         | division      | store         | price         | quantity      | linkCode        | promoCode     | timestamp                                            | regularPrice  | regularNFor   | referencePriceAmt | effDate                           | upc             | itemId            | item_id         | sell_by       | order_by      | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | labelCode     | twoTierEligibleFlag |
      | 'DELETE_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '1416202500000' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'DELETE_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '1416202500000' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'LINKED_OFFER_DELETE_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016104' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '1416202500000' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
      | 'UPSERT_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | 10.10         | 1             | 11.90             | parser.getDate("MM/dd/yyyy", -20) | '1416202500000' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | 'TWTR'        | 'Y'                 |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016104' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.99'        | 1             | '0'           | 'N'            | '#notpresent' | '#notpresent'       |
      | 'SPA_EPC_NETVALUE_MODIFY'     | '014'         | '00383'       | 5.99          | 1             | '0010000016104' | '16104'       | parser.getDate("yyyy-MM-dd", -10) + 'T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | ['1416202500000'] | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'       |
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
    * def operator_id_val = spa_epc_netvalue_modify.jsonPayload.operatorId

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
    # PATH C: MODIFY over Two-Tier POSH record with linked offer.
    # isTwoTier(currentPrice) = true (two_tier_eligible_flag='Y' AND reference_price_amt=11.90).
    # → two_tier_eligible_flag, label_cd (TWTR), reference_price_amt, reference_nfor_cnt all cleared to null BEFORE processing.
    # After clearing: label_cd='null' + promo present → calcDisplayTemplate → 'YellowTag' (epc_display_template_txt).
    # POSH display_template_txt = 'PriceDrop' (set from TWTR label + reference_price_amt before clearing — preserved by SPA MODIFY).
    # linked_offer_cd PRESERVED from POSH (empty string "" — MODIFY never writes this column).
    * def regular_effective_ts = effective_date_tmp
    * def expected_store_price =
      """
      {
      store_prices_row                    : #(store_prices_row),
      linked_offer_details_lkp_row        : #(linked_offer_details_lkp_row),
      upc                                 : #(upc),
      type                                : #(type),
      spa_effective_date                  : #(actual_spa_effective_date),
      epc_regular_price                   : #(spa_regular_price),
      epc_regular_nfor                    : #(spa_regular_nfor),
      regular_price                       : #(pos_regular_price),
      regular_nfor                        : #(pos_regular_nfor),
      regular_effective_ts                : #(regular_effective_ts),
      regular_expiration_ts               : 'null',
      unit_factor_amt                     : #(upsert_price_info.untFtrAm),
      unit_size_cd                        : #(upsert_price_info.untPrcSizeCd),
      unit_per_cd                         : #(upsert_price_info.untOvdCd),
      unit_of_measure                     : 'null',
      upc_type                            : 'BASE',
      recall_flg                          : 'null',
      epc_linked_offer_cd                 : #(actual_link_code),
      expected_linked_offer_cd            : '',
      sell_by                             : 'null',
      order_by                            : 'null',
      avg_weight                          : 'null',
      posh_promo_qty_limit                : 'null',
      two_tier_eligible_flag              : 'null',
      label_cd                            : 'null',
      reference_price_amt                 : 'null',
      reference_nfor_cnt                  : 'null',
      display_template_txt                : 'PriceDrop',
      electronic_article_surveillance_cd  : #(upsert_price_info.easCd),
      women_infant_child_flg              : #(upsert_price_info.wicFl),
      fee_links_cd                        : #(upsert_price_info.depPluNo),
      price_required_flg                  : #(upsert_price_info.prcReqFl),
      quantity_required_flg               : #(upsert_price_info.itmReqFl),
      tare_weight_cd                      : #(upsert_price_info.newTareCd),
      restricted_sale_item_cd             : #(upsert_price_info.rstSlsCd),
      fsa_flg                             : #(upsert_price_info.fsaFl),
      operator_id                         : #(operator_id_val)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_over_posh_with_linked_offer', expected_store_price)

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
      | 'DELETE_PRICE_INFO'           | '0010000016105'  | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '0010000016105' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012502' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '0010000016105' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO'           | '0010000016105'  | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | 19.10         | 2             | 15.00             | parser.getDate("MM/dd/yyyy") |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'    | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                   | '014'         | '014'         | '0010000012502' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '0'           | 1             | '30'          | 'P'            | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
      | 'SPA_EPC_NETVALUE_CREATE'     | '#notpresent'    | '00383'       | ['0010000016105'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 7.00          | 1             | '0010000012502' | '12502'       | parser.getDate("yyyy-MM-dd") + 'T14:52:32.783Z' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                |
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
  Scenario: spa_net_value_modify events removing linked offer (to WhiteTag)
    * table events
      | event                         | division      | store         | price         | quantity      | linkCode      | promoCode     | timestamp                                            | regularPrice  | regularNFor   | referencePriceAmt | effDate                           | upc             | itemId            | item_id         | sell_by       | order_by      | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | itemIds       | promoPrice    | promoNFor     | promoEffectiveDate                | promoExpirationDate              | maxCpnQty     | cpnNo           |
      | 'DELETE_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '0010000016106' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent'   |
      | 'DELETE_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '0010000016106' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent'   |
      | 'LINKED_OFFER_DELETE_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016203' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent'   |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '0010000016106' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent'   |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'         | '014'         | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000016203' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '6.99'        | 1             | '0'           | 'N'            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent'   |
      | 'UPSERT_PRICE_INFO'           | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | 12.10         | 1             | 11.50             | parser.getDate("MM/dd/yyyy", -20) | '0010000016106' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | 6.99          | 1             | parser.getDate("MM/dd/yyyy", -20) | parser.getDate("MM/dd/yyyy", 20) | 99            | '0010000016203' |
      | 'SPA_EPC_NETVALUE_MODIFY'     | '014'         | '00383'       | 9.39          | 1             | ''            | ''            | parser.getDate("yyyy-MM-dd", -20) + 'T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent'   | ['0010000016106'] | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent'   |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def upsert_price_info = payloads_array[5]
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
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def operator_id_val = spa_epc_netvalue_modify.jsonPayload.operatorId

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer, upsert_item_attr, upsert_linked_offer, upsert_price_info] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # PATH C: MODIFY over POSH record with linked offer.
    # regular_price/nfor/effective_ts/expiration_ts PRESERVED from POSH.
    # linked_offer_cd PRESERVED from POSH (empty string "" — MODIFY never writes this column).
    # No two-tier eligible flag in POSH payload → label_cd and reference_price_amt are NOT cleared.
    * def regular_effective_ts = effective_date_tmp
    * def expected_store_price =
      """
      {
    store_prices_row                    : #(store_prices_row),
    upc                                 : #(upc),
    type                                : #(type),
    spa_effective_date                  : #(actual_spa_effective_date),
    epc_regular_price                   : #(spa_regular_price),
    epc_regular_nfor                    : #(spa_regular_nfor),
    regular_price                       : #(pos_regular_price),
    regular_nfor                        : #(pos_regular_nfor),
    regular_effective_ts                : #(regular_effective_ts),
    regular_expiration_ts               : 'null',
    label_cd                            : #(upsert_price_info.labelCode),
    reference_price_amt                 : #(upsert_price_info.referencePriceAmt),
    reference_nfor_cnt                  : #(upsert_price_info.referenceNFor),
    unit_factor_amt                     : #(upsert_price_info.untFtrAm),
    unit_size_cd                        : #(upsert_price_info.untPrcSizeCd),
    unit_per_cd                         : #(upsert_price_info.untOvdCd),
    unit_of_measure                     : 'null',
    upc_type                            : 'BASE',
    recall_flg                          : 'null',
    sell_by                             : 'null',
    order_by                            : 'null',
    avg_weight                          : 'null',
    display_template_txt                : 'WhiteTag',
    electronic_article_surveillance_cd  : #(upsert_price_info.easCd),
    women_infant_child_flg              : #(upsert_price_info.wicFl),
    fee_links_cd                        : #(upsert_price_info.depPluNo),
    price_required_flg                  : #(upsert_price_info.prcReqFl),
    quantity_required_flg               : #(upsert_price_info.itmReqFl),
    tare_weight_cd                      : #(upsert_price_info.newTareCd),
    restricted_sale_item_cd             : #(upsert_price_info.rstSlsCd),
    fsa_flg                             : #(upsert_price_info.fsaFl),
    two_tier_eligible_flag              : 'N',
    operator_id                         : #(operator_id_val)
    }
    """
    And karate.call(store_prices_spa_validator_path + '@validate_over_posh_no_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, delete_linked_offer] })