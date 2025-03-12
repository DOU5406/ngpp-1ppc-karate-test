Feature: epc non posh consumer
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                               | upc             | division      | store         | regularPrice | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate  | effDate       | itemId           | linkedOffer     | percentOffItems | centsOffAmount | timestamp                  |
      | 'UPSERT_PRICE_INFO'                 | '1702202400000' | '014'         | '00383'       |  9.95        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   |  10.0             | 'L'           | 'R014'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR'                    | '#notpresent'   | '014'         | '00383'       |  9.80        | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400000'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '2025-02-17T09:50:59.215Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400001' | '014'         | '00383'       |  12          | 2             |  10.50        | 2             | 99            | '0010000024198' |  11.50            | null          |  'PSF1'       | 0             | null          | null          | 1             | '#notpresent' | '02/13/2025'       | '05/13/2027'         | '01/13/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR'                    | '#notpresent'   | '014'         | '00383'       |  11.80       | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400001'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '2025-02-17T09:50:59.215Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400002' | '014'         | '00383'       |  10.99       | 1             |  9.50         | 1             | 99            | '0010000024198' |  10.50            | null          | 'PSF1'        | 0             | null          | null          | 1             | '#notpresent' | '02/13/2025'       | '05/13/2027'         | '01/13/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00383'       |'#notpresent' |'#notpresent'  |  9.10         | 1             | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2026-12-31'         | '#notpresent' | '1702202400002'  | '24198'         | '#notpresent'   | '#notpresent'  | '2025-02-17T09:50:59.215Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400003' | '014'         | '00383'       | 5.70         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'T'           | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '02/10/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400003'  | '13733'         | '#notpresent'   | '#notpresent'  | '2025-02-16T09:50:19.215Z' |
      | 'INSERT_CENTSOFF_BY_LINKED_OFFER'   | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '13733'         | '#notpresent'   |  0.80          | '2025-02-20T19:30:03.815Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400004' | '014'         | '00383'       | 10.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'T'           | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '02/11/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400004'  | '10375'         | '#notpresent'   | '#notpresent'  | '2025-02-15T08:51:39.215Z' |
      | 'INSERT_PERCENTOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '10375'         | '0.60'          | '#notpresent'  | '2025-02-20T19:30:03.815Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400005' | '014'         | '00383'       | 33.12        | 2             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'T'           | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '02/12/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400005'  | '10257'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |
      | 'INSERT_REGULAR_BY_LINKED_OFFER'    | '#notpresent'   | '014'         | '00383'       | 31.50        | 2             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '10257'         | '#notpresent'   | '#notpresent'  | '2025-02-20T19:30:03.815Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400006' | '014'         | '00383'       | 24           | 4             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'T'           | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '02/15/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400006'  | '14899'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400007' | '014'         | '00383'       | 24           | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'T'           | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '02/15/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400007'  | '16899'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |
      | 'DELETE_PROMO'                      | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400007'  | '16899'         | '#notpresent'   | '#notpresent'  | '#notpresent'              |

      | 'UPSERT_PRICE_INFO'                 | '1702202400008' | '014'         | '00383'       | 24           | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'T'           | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '02/15/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400008'  | '16899'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE'  | '#notpresent'   | '014'         | '00383'       | 10.99        | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400008'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '2025-02-18T11:53:39.215Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400009' | '014'         | '00383'       |  10.99       | 1             |  '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent'   |  10.50            | null          | 'T'           | 0             | null          | null          | 1             | '#notpresent' | '02/13/2025'       | '05/13/2027'         | '01/13/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400009'  | '24198'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' |  9.10         | 1             | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2026-12-31'         | '#notpresent' | '1702202400009'  | '24198'         | '#notpresent'   | '#notpresent'  | '2025-02-17T09:50:59.215Z' |
      | 'DELETE_PROMO'                      | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400009'  | '24198'         | '#notpresent'   | '#notpresent'  | '#notpresent'              |

      | 'UPSERT_PRICE_INFO'                 | '1702202400010' | '014'         | '00383'       |  22.50       | 1             |  18.10         | 1             | 99            | '0010000024198' |  10.50            | null          | 'NEWI'        | 0             | null          | null          | 1             | '#notpresent' | '02/27/2025'       | '05/13/2025'         | '02/26/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '1702202400010' | '014'         | '00383'       |  24.19       | 1             |  19.50         | 1             | 99            | '0010000024198' |  12.99            | null          | 'NEWI'        | 0             | null          | null          | 1             | '#notpresent' | '12/13/2025'       | '05/13/2026'         | '12/12/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00383'       |'#notpresent' |'#notpresent'  |  17.15         | 1             | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2025-11-11'         | '#notpresent' | '1702202400010'  | '24198'         | '#notpresent'   | '#notpresent'  | '2025-02-27T09:50:59.215Z' |


  * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
  @regression
  Scenario: Validate streaming for "INSERT_REGULAR" after a Regular Retail Upsert

    * def upsert_price_info_payload = payloads_array[0]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[0])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[1])
    * def type = payloads_array[1].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_REGULAR" after a Promo Upsert

    * def upsert_price_info_payload = payloads_array[2]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[2])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[3])
    * def type = payloads_array[3].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    * karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_PROMO" after a Promo Upsert

    * def upsert_price_info_payload = payloads_array[4]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[4])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[5])
    * def type = payloads_array[5].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_CENTSOFF_BY_LINKED_OFFER" after an INSERT_LINKED_OFFER for an Item

    * def upsert_price_info_payload = payloads_array[6]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[6])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[7])
    And def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[8])
    * def type = payloads_array[8].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_PERCENTOFF_BY_LINKED_OFFER" after an INSERT_LINKED_OFFER for an Item

    * def upsert_price_info_payload = payloads_array[9]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[9])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[10])
    And def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[11])
    * def type = payloads_array[11].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_REGULAR_BY_LINKED_OFFER" after an INSERT_LINKED_OFFER for an Item

    * def upsert_price_info_payload = payloads_array[12]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[12])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[13])
    And def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[14])
    * def type = payloads_array[14].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_LINKED_OFFER" for a Regular Retail Upsert

    * def upsert_price_info_payload = payloads_array[15]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[15])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[16])
    * def type = payloads_array[16].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "DELETE_PROMO" after an Regular Retail Upsert

    * def upsert_price_info_payload = payloads_array[17]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[17])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[18])
    And def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[19])
    * def type = payloads_array[19].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_REGULAR_WITH_PROMO_DELETE" for a INSERT LINKED OFFER

    * def upsert_price_info_payload = payloads_array[20]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[20])

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[21])
    And def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[22])
    * def type = payloads_array[22].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    And karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "DELETE_PROMO" after another INSERT_PROMO

    * def upsert_price_info_payload = payloads_array[23]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[23])

    #Produce epc's INSERT_REGULAR in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[24])
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[25])
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[26])
    * def type = payloads_array[26].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    * karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate streaming for "INSERT_PROMO" just for the current price

    * def upsert_price_info_payload = payloads_array[27]

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

     #Cleaning out the existing data with delete_price_info in desp
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[27])

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[28])

    #Produce epc's INSERT_REGULAR in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[29])
    * def type = payloads_array[29].emergencyPriceChanges[0].eventType

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    * karate.log(store_prices_row)

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store, "type": type}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})