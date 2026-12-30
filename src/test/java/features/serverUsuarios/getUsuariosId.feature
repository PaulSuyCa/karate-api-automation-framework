@TOTAL
@ServerUsuarios
@GetServerUsuariosId
Feature: Consultar usuario por ID

  Background:
    * url baseServerUsuarios
    * def Cleanup = Java.type('helpers.ScenarioCleanup')
    * def cleanup = new Cleanup(baseServerUsuarios)
    * configure afterScenario = function(){ karate.get('cleanup').close() }
    * def userSchema = read('classpath:resources/schema/serverUsuarios/getUsuarios.json').usuarios[0]

  Scenario: Consultar usuario existente por ID
    * def payload = call read('classpath:helpers/generateUserData.js')
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser
    Given path 'usuarios', user._id
    When method get
    Then status 200
    And match response == userSchema
    And match response == user

  Scenario: Rechazar ID de formato inválido
    Given path 'usuarios', 'id-invalido'
    When method get
    Then status 400
    And match response == { id: 'id deve ter exatamente 16 caracteres alfanuméricos' }

  Scenario: Consultar ID válido que ya no existe
    * def payload = call read('classpath:helpers/generateUserData.js')
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser
    Given path 'usuarios', user._id
    When method delete
    Then status 200
    And match response == { message: 'Registro excluído com sucesso' }
    Given path 'usuarios', user._id
    When method get
    Then status 400
    And match response == { message: 'Usuário não encontrado' }
