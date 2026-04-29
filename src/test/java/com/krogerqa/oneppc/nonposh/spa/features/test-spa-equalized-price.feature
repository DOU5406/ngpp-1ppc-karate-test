Feature: spa_net_value_modify equalized price denomination tests over POSH records

  # Group #8: Equalized price denomination edge cases
  # Formula: raw = epc_regular_price / (nFor × unit_factor_amt)
  #   raw > 0.999944  → DOLLAR denomination (amount = raw)
  #   raw ≤ 0.999944  → CENT denomination  (amount = raw × 100)
  # unit_factor_amt is preserved from the POSH row (set via UPSERT_PRICE_INFO).
  # Default POSH unit pricing: untPrcSizeCd='D', untOvdCd='D' → key 'DD' not in
  # FACTOR_CODE_MAP → factorCode=1.0, so raw = price / (nFor × untFtrAm).

  Background:
    * def default_expiration_ts = "9999-12-31T00:00:00Z"
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  @regression
  Scenario: spa_net_value_modify over POSH produces DOLLAR denomination equalized price (raw gt 0.999944)
    # price=12.10, nFor=1, untFtrAm=1 → raw = 12.10 / (1 × 1) = 12.10 > 0.999944 → DOLLAR
    # epc_regular_equalized_price_denomination = 'DOLLAR'
    * table events
      | event                     | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode      | promoCode     | timestamp                                            | regularPrice  | regularNFor   | referencePriceAmt | effDate                           | untFtrAm      |
      | 'DELETE_PRICE_INFO'       | '0001141055021' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |
      | 'DELETE_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055021' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055021' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_PRICE_INFO'       | '0001141055021' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | 12.10         | 1             | 0.0               | parser.getDate("MM/dd/yyyy", -20) | 1             |
      | 'SPA_EPC_NETVALUE_MODIFY' | '#notpresent'   | '00383'       | ['0001141055021'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 12.10         | 1             | ''            | ''            | parser.getDate("yyyy-MM-dd", -10) + 'T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def spa_epc_netvalue_modify = payloads_array[4]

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
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, upsert_item_attr, upsert_price_info] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate record was successfully updated in store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # PATH C: MODIFY over POSH, no linked offer → WhiteTag.
    # unit_factor_amt=1, untPrcSizeCd='D', untOvdCd='D' → factorCode=1.0
    # raw = 12.10 / (1 × 1) = 12.10 > 0.999944 → DOLLAR denomination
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

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Teardown test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr] })

  @regression
  Scenario: spa_net_value_modify over POSH produces CENT denomination equalized price (raw le 0.999944)
    # price=6.39, nFor=1, untFtrAm=10 → raw = 6.39 / (1 × 10) = 0.639 ≤ 0.999944 → CENT
    # epc_regular_equalized_price_denomination = 'CENT'; amount = 0.639 × 100 = 63.90
    * table events
      | event                     | upc             | store         | itemId            | division      | item_id         | sell_by       | order_by      | price         | quantity      | linkCode      | promoCode     | timestamp                                            | regularPrice  | regularNFor   | referencePriceAmt | effDate                           | untFtrAm      |
      | 'DELETE_PRICE_INFO'       | '0001141055022' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |
      | 'DELETE_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055022' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'        | '#notpresent'   | '#notpresent' | '#notpresent'     | '#notpresent' | '0001141055022' | 'Unit'        | 'Unit'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_PRICE_INFO'       | '0001141055022' | '00383'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                                        | 6.39          | 1             | 0.0               | parser.getDate("MM/dd/yyyy", -20) | 10            |
      | 'SPA_EPC_NETVALUE_MODIFY' | '#notpresent'   | '00383'       | ['0001141055022'] | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | 6.39          | 1             | ''            | ''            | parser.getDate("yyyy-MM-dd", -10) + 'T09:50:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                     | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def spa_epc_netvalue_modify = payloads_array[4]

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
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, upsert_item_attr, upsert_price_info] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate record was successfully updated in store_prices table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record in table
    # PATH C: MODIFY over POSH, no linked offer → WhiteTag.
    # unit_factor_amt=10, untPrcSizeCd='D', untOvdCd='D' → factorCode=1.0
    # raw = 6.39 / (1 × 10) = 0.639 ≤ 0.999944 → CENT denomination; amount = 63.90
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

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Teardown test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr] })
