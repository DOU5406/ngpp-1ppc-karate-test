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
     # load app utils to read fata from the json file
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
    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * print generatedPayloads