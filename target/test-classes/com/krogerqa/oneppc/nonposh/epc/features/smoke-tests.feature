Feature: non posh consumer
  Background:
    * configure ssl = true
    * def Cassandra_Java = Java.type('com.krogerqa.karatecentral.db.Cassandra')
    * def Convert_ResultSet = Java.type('com.krogerqa.karatecentral.db.CassandraResultSetConverter')
    * def cassandra_session = Cassandra_Java.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * def setepctimestamp = "2024-07-30T16:24:07.007Z"
    * def app_util = karate.call('classpath:com/krogerqa/oneppc/commonfeatures/apputils.feature')

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_PERCENTOFF_BY_LINKED_OFFER-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array

    * table list_of_items
      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode|effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
      |'6997410844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
      |'6997410844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
      |'6997410844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
      |'7997410844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
      |'7997410844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
      |'7997410844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
      |'8997410844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
      |'8997410844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
      |'8997410844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'3997410844806'|'Unit'  |'Unit'   |'1'                 |
      |'4997410844806'|'Unit'  |'Unit'   |'1'                 |
      |'5997410844806'|'Unit'  |'Unit'   |'1'                 |

    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes);
    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))

#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat();
    * print final_one_ppc_store_prices
    * match each final_one_ppc_store_prices ==
                      """
                        read('classpath:com/krogerqa/oneppc/payloads/expected_store_price.json');
                      """

    * table emergencyPriceChange
      |division|store  |linkedOffer|percentOffItems|timestamp                 |eventType                          |
      |'014'   |'00383'|'10375'    |0.7            |'2024-09-30T15:33:29.029Z'|'INSERT_PERCENTOFF_BY_LINKED_OFFER'|

    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/payloads/insert_percentoff_by_linked_offer.json');
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc);
    * testUtility.sleep(10)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat();
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * match each final_one_ppc_store_prices ==
        """
          read('classpath:com/krogerqa/oneppc/payloads/expected_store_price.json');
        """