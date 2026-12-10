Feature: Compatibilidad del motor Karate con Java 21

  Scenario: Ejecutar peticion HTTP contra servidor local
    Given url karate.properties['smoke.baseUrl']
    And path 'health'
    When method get
    Then status 200
    And match response == { status: 'ok' }

  Scenario: Generar datos dinamicos y validar esquema
    * def user = call read('classpath:helpers/generateUserData.js')
    * match user == { nome: '#string', email: '#string', password: '#string', administrador: 'true' }
    * assert user.email.indexOf('@') > 0
