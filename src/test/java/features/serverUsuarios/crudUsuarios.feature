@TOTAL
@ServerUsuarios
@Crud
Feature: Ciclo de vida completo de un usuario propio

  Background:
    * url baseServerUsuarios
    * def Cleanup = Java.type('helpers.ScenarioCleanup')
    * def cleanup = new Cleanup(baseServerUsuarios)
    * configure afterScenario = function(){ karate.get('cleanup').close() }
    * def userSchema = read('classpath:resources/schema/serverUsuarios/getUsuarios.json').usuarios[0]

  Scenario: Crear, rechazar duplicado, consultar, actualizar y eliminar
    * def payload = call read('classpath:helpers/generateUserData.js')
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser
    Given path 'usuarios'
    And request payload
    When method post
    Then status 400
    And match response == { message: 'Este email já está sendo usado' }
    Given path 'usuarios'
    And param email = user.email
    When method get
    Then status 200
    And match response.quantidade == 1
    And match response.usuarios == '#[1]'
    And match response.usuarios[0] == user
    * copy updated = payload
    * set updated.nome = payload.nome + '_updated'
    Given path 'usuarios', user._id
    And request updated
    When method put
    Then status 200
    And match response == { message: 'Registro alterado com sucesso' }
    * set updated._id = user._id
    Given path 'usuarios', user._id
    When method get
    Then status 200
    And match response == updated
    Given path 'usuarios', user._id
    When method delete
    Then status 200
    And match response == { message: 'Registro excluído com sucesso' }
    Given path 'usuarios', user._id
    When method get
    Then status 400
    And match response == { message: 'Usuário não encontrado' }
