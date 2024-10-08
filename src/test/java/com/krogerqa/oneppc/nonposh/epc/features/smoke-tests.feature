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
 