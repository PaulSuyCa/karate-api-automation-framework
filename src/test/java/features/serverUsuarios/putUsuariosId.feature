@TOTAL
@ServerUsuarios
@PutServerUsuariosId
Feature: Actualizar y validar usuarios

  Background:
    * url baseServerUsuarios
    * def Cleanup = Java.type('helpers.ScenarioCleanup')
    * def cleanup = new Cleanup(baseServerUsuarios)
    * configure afterScenario = function(){ karate.get('cleanup').close() }
    * def userSchema = read('classpath:resources/schema/serverUsuarios/getUsuarios.json').usuarios[0]
    * def payload = call read('classpath:helpers/generateUserData.js')
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser

  Scenario: Actualizar usuario propio y comprobar persistencia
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

  Scenario: Rechazar actualización con email de otro usuario
    * def otherPayload = call read('classpath:helpers/generateUserData.js')
    * def other = call read('classpath:helpers/createUser.feature') { payload: '#(otherPayload)' }
    * copy updated = payload
    * set updated.email = other.expectedUser.email
    Given path 'usuarios', user._id
    And request updated
    When method put
    Then status 400
    And match response == { message: 'Este email já está sendo usado' }

  Scenario Outline: Rechazar actualización sin el campo obligatorio <Campo>
    * copy updated = payload
    * remove updated.<Campo>
    Given path 'usuarios', user._id
    And request updated
    When method put
    Then status 400
    And match response == { <Campo>: "<Campo> é obrigatório" }

    Examples:
      | Campo         |
      | nome          |
      | email         |
      | password      |
      | administrador |

  Scenario Outline: Rechazar actualización con campo <Campo> vacío
    * copy updated = payload
    * set updated.<Campo> = ''
    Given path 'usuarios', user._id
    And request updated
    When method put
    Then status 400
    And match response == { <Campo>: "<Mensaje>" }

    Examples:
      | Campo         | Mensaje                                  |
      | nome          | nome não pode ficar em branco            |
      | email         | email não pode ficar em branco           |
      | password      | password não pode ficar em branco        |
      | administrador | administrador deve ser 'true' ou 'false'  |

  Scenario: Rechazar actualización con objeto JSON vacío
    Given path 'usuarios', user._id
    And request {}
    When method put
    Then status 400
    And match response ==
      """
      {
        nome: 'nome é obrigatório',
        email: 'email é obrigatório',
        password: 'password é obrigatório',
        administrador: 'administrador é obrigatório'
      }
      """

  Scenario: Rechazar actualización sin ID en el path
    Given path 'usuarios'
    And request payload
    When method put
    Then status 405
    And match response.message contains 'Não é possível realizar PUT'

  Scenario: Crear usuario por PUT cuando el ID no existe
    * def newPayload = call read('classpath:helpers/generateUserData.js')
    * def missingId = (Java.type('java.util.UUID').randomUUID() + '').replace(/-/g, '').substring(0, 16)
    Given path 'usuarios', missingId
    And request newPayload
    When method put
    Then status 201
    * def newId = response._id
    * eval cleanup.trackUser(newId)
    And match response == read('classpath:resources/schema/serverUsuarios/postUsuarios.json')
    * set newPayload._id = newId
    Given path 'usuarios', newId
    When method get
    Then status 200
    And match response == newPayload
