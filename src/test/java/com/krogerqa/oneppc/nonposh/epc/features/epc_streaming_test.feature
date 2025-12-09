Feature: epc non posh consumer
  Background:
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
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400007'  | '16901'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |
      | 'DELETE_PROMO'                      | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400007'  | '16901'         | '#notpresent'   | '#notpresent'  | '#notpresent'              |

      | 'UPSERT_PRICE_INFO'                 | '1702202400008' | '014'         | '00383'       | 24           | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'T'           | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '02/15/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400008'  | '16902'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE'  | '#notpresent'   | '014'         | '00383'       | 10.99        | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400008'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '2025-02-18T11:53:39.215Z' |

      | 'UPSERT_PRICE_INFO'                 | '1702202400009' | '014'         | '00383'       |  10.99       | 1             |  '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent'   |  10.50            | null          | 'T'           | 0             | null          | null          | 1             | '#notpresent' | '02/13/2025'       | '05/13/2027'         | '01/13/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400009'  | '24198'         | '#notpresent'   | '#notpresent'  | '2025-02-17T11:53:39.215Z' |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' |  9.10         | 1             | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2026-12-31'         | '#notpresent' | '1702202400009'  | '24198'         | '#notpresent'   | '#notpresent'  | '2025-02-17T09:50:59.215Z' |
      | 'DELETE_PROMO'                      | '#notpresent'   | '014'         | '00383'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '1702202400009'  | '24198'         | '#notpresent'   | '#notpresent'  | '#notpresent'              |

      | 'UPSERT_PRICE_INFO'                 | '1702202400010' | '014'         | '00383'       |  22.50       | 1             |  18.10         | 1             | 99            | '0010000024198' |  10.50            | null          | 'NEWI'        | 0             | null          | null          | 1             | '#notpresent' | '02/27/2025'       | '05/13/2025'         | '02/26/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '1702202400010' | '014'         | '00383'       |  24.19       | 1             |  19.50         | 1             | 99            | '0010000024198' |  12.99            | null          | 'NEWI'        | 0             | null          | null          | 1             | '#notpresent' | '12/13/2025'       | '05/13/2026'         | '12/12/2025'  | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00383'       |'#notpresent' |'#notpresent'  |  17.15         | 1             | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2025-11-11'         | '#notpresent' | '1702202400010'  | '24198'         | '#notpresent'   | '#notpresent'  | '2025-02-27T09:50:59.215Z' |

  * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

    * table events
      | event                         | cpurKma | cpurDiv | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty | cpurCentsOff  | cpurPcntItems | cpurBuyxGet1  | cpurCouponType |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000014899' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '20'          | 1          | '#notpresent' | '#notpresent' | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000024198' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '20'          | 1          | '#notpresent' | '#notpresent' | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000013733' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '#notpresent' | 1          | '0.79'        | '#notpresent' | '#notpresent' | 'C'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000010257' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '#notpresent' | 1          | '0.50'        | '#notpresent' | '#notpresent' | 'C'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000016901' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '20'          | 1          | '#notpresent' | '#notpresent' | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000016902' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '10'          | 1          | '#notpresent' | '#notpresent' | '#notpresent' | 'N'            |

    * def loud_payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @regression
  Scenario: Validate streaming for "INSERT_REGULAR" after a Regular Retail Upsert
    * def upsert_price_info_payload = payloads_array[0]
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    * def type = payloads_array[1].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[1])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[1])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[3].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[3])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[2])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_REGULAR in desp
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[3])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[5].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[4])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_PROMO in desp
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[5])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_PROMO"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[8].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[7])
    And karate.log(payloads_array[8])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[6])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[2])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_REGULAR in desp
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[7])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[8])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_CENTSOFF_BY_LINKED_OFFER"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[11].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[10])
    And karate.log(payloads_array[11])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[9])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_REGULAR in desp
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[10])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_PERCENTOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[11])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_PERCENTOFF_BY_LINKED_OFFER"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[14].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[13])
    And karate.log(payloads_array[14])
    And karate.log(loud_payloads_array[3])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[12])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[3])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[13])

    #Validate epc applied
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_LINKED_OFFER"}).store_prices_row

    #Produce epc's INSERT_REGULAR_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[14])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR_BY_LINKED_OFFER"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[16].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(loud_payloads_array[0])
    And karate.log(payloads_array[16])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[0])

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[15])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[16])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_LINKED_OFFER"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[19].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[18])
    And karate.log(payloads_array[19])
    And karate.log(loud_payloads_array[4])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[17])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[18])

    #Validate epc applied
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_LINKED_OFFER"}).store_prices_row

    #Produce epc's DELETE_PROMO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[19])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "DELETE_PROMO"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[22].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[21])
    And karate.log(payloads_array[22])
    And karate.log(loud_payloads_array[5])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[20])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[5])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[21])

    #Validate epc applied
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_LINKED_OFFER"}).store_prices_row

    #Produce epc's INSERT_REGULAR_WITH_PROMO_DELETE in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[22])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR_WITH_PROMO_DELETE"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[26].emergencyPriceChanges[0].eventType
    * def linked_offer_cd_13_digits = '00100000' + payloads_array[24].emergencyPriceChanges[0].linkedOffer

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[24])
    And karate.log(payloads_array[23])
    And karate.log(payloads_array[25])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[23])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[1])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[24])

    #Validate epc applied
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_LINKED_OFFER"}).store_prices_row

    #Produce epc's INSERT_PROMO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[25])

    #Validate epc applied
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_PROMO"}).store_prices_row

    #Produce epc's DELETE_PROMO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[26])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "DELETE_PROMO"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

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
    * def type = payloads_array[29].emergencyPriceChanges[0].eventType

    Given karate.log(upsert_price_info_payload)
    And karate.log(payloads_array[28])
    And karate.log(payloads_array[29])

     #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[27])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[28])

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_PROMO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[29])

    #Get row from store_prices tables
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_PROMO"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message',  {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})