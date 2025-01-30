Feature: posh consumer
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @smoke
  Scenario Outline: <scenario>
    * table events
      | event               | upc             | division | store   | labelCode | regularPrice | untFtrAm | untPrcSizeCd | untOvdCd | easCd | referenceNFor | promoPrice | promoNFor | maxCpnQty | cpnNo           | referencePriceAmt | loyaltyFlag | effDate                                                                             | promoEffectiveDate                                                                  | promoExpirationDate                                                                  |
      | 'UPSERT_PRICE_INFO' | '9988774593001' | '014'    | '00383' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             |            |           |           |                 |                   |             |                                                                                     |                                                                                     |                                                                                      |
      | 'UPSERT_PRICE_INFO' | '9988774593002' | '014'    | '00383' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             | 4          | 1         | 90        | '0010000010375' | '6.29'            | 'P'         | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 60) |
      | 'UPSERT_PRICE_INFO' | '9988774593003' | '014'    | '00383' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             |            |           |           |                 |                   |             |                                                                                     |                                                                                     |                                                                                      |
      | 'UPSERT_PRICE_INFO' | '9988774593004' | '014'    | '00406' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             | 4          | 1         | 90        | '0010000010376' | '6.29'            | 'P'         | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 60) |

    Given def payload = karate.call('payload-generator.feature', { data: { events: events } }).final_payloads
    And def upsert_price_info_payload = payload[<payload_no>]
    And print upsert_price_info_payload

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

    #Get facility id
    #And def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    #And def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    #And def facility_id = dlt_facility_id_xref_row.facility_id

    #Get row from store_prices tables
    #And def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    #And json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date_tmp)[0]
    #And print store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store}).message
    And match message.itemId == upc

    #Validate DESP Kafka nmessage
    #And karate.call('desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store})

    Examples:
      | scenario                                                   | payload_no |
      | upsert-price-info for a item on retail                     | 0          |
      | upsert-price-info for a item linked to percent off promo   | 1          |
      | upsert-price-info for a item on retail 1                   | 2          |
      | upsert-price-info for a item linked to percent off promo 2 | 3          |

  @smoke
  Scenario Outline: <scenario>
    * table events
      | event               | upc             | division | store   | labelCode | regularPrice | untFtrAm | untPrcSizeCd | untOvdCd | easCd | referenceNFor | promoPrice | promoNFor | maxCpnQty | cpnNo           | referencePriceAmt | loyaltyFlag | effDate                                                                             | promoEffectiveDate                                                                  | promoExpirationDate                                                                  |
      | 'UPSERT_PRICE_INFO' | '9988774593005' | '014'    | '00383' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             |            |           |           |                 |                   |             |                                                                                     |                                                                                     |                                                                                      |
      | 'UPSERT_PRICE_INFO' | '9988774593006' | '014'    | '00383' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             | 4          | 1         | 90        | '0010000010377' | '6.29'            | 'P'         | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 60) |
      | 'UPSERT_PRICE_INFO' | '9988774593007' | '014'    | '00383' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             |            |           |           |                 |                   |             |                                                                                     |                                                                                     |                                                                                      |
      | 'UPSERT_PRICE_INFO' | '9988774593008' | '014'    | '00406' | 'R014'    | '22.95'      | 0        | null         | null     | null  | 5             | 4          | 1         | 90        | '0010000010378' | '6.29'            | 'P'         | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 0) | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy", 60) |

    Given def payload = karate.call('payload-generator.feature', { data: { events: events } }).final_payloads
    And def upsert_price_info_payload = payload[<payload_no>]
    And print upsert_price_info_payload

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"

    #Cleaning out the existing data with delete_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

    #Get Desp Kafka message
    And json message = karate.call('desp-consumer.feature@get_message', {"upc": upc, "division": division, "store": store}).message
    And match message.itemId == upc

    Examples:
      | scenario                                                    | payload_no |
      | upsert-price-info for a item on retail      1               | 0          |
      | upsert-price-info for a item linked to percent off promo  2 | 1          |
      | upsert-price-info for a item on retail 3                    | 2          |
      | upsert-price-info for a item linked to percent off promo 4  | 3          |


