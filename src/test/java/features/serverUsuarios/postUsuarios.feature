@TOTAL
@ServerUsuarios
@PostServerUsuarios
Feature: Validaciones de registro de usuarios

  Background:
    * url baseServerUsuarios + '/usuarios'
    * def Cleanup = Java.type('helpers.ScenarioCleanup')
    * def cleanup = new Cleanup(baseServerUsuarios)
    * configure afterScenario = function(){ karate.get('cleanup').close() }
    * def body = call read('classpath:helpers/generateUserData.js')

  Scenario Outline: Rechazar registro sin el campo obligatorio <Campo>
    * remove body.<Campo>
    Given request body
    When method post
    * if (responseStatus == 201) cleanup.trackUser(response._id)
    Then status 400
    And match response == { <Campo>: "<Campo> é obrigatório" }

    Examples:
      | Campo         |
      | nome          |
      | email         |
      | password      |
      | administrador |

  Scenario: Rechazar registro con objeto JSON vacío
    Given request {}
    When method post
    * if (responseStatus == 201) cleanup.trackUser(response._id)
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

  Scenario Outline: Rechazar registro con el campo <Campo> vacío
    * set body.<Campo> = ''
    Given request body
    When method post
    * if (responseStatus == 201) cleanup.trackUser(response._id)
    Then status 400
    And match response == { <Campo>: "<Mensaje>" }

    Examples:
      | Campo         | Mensaje                                 |
      | nome          | nome não pode ficar em branco           |
      | email         | email não pode ficar em branco          |
      | password      | password não pode ficar em branco       |
      | administrador | administrador deve ser 'true' ou 'false' |
