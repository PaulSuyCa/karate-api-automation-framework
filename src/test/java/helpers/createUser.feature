@ignore
Feature: Crear usuario propio para un escenario

  Scenario:
    Given url baseServerUsuarios
    And path 'usuarios'
    And request payload
    When method post
    Then status 201
    * def userId = response._id
    * eval cleanup.trackUser(userId)
    And match response == read('classpath:resources/schema/serverUsuarios/postUsuarios.json')
    * copy expectedUser = payload
    * set expectedUser._id = userId
