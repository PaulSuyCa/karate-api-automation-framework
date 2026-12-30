@TOTAL
@ServerUsuarios
@PostServerUsuarios
Feature: Validaciones de registro de usuarios

  Background:
    * url baseServerUsuarios + '/usuarios'
    * def body = call read('classpath:helpers/generateUserData.js')

  Scenario Outline: Rechazar registro sin el campo obligatorio <Campo>
    * remove body.<Campo>
    Given request body
    When method post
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
    Then status 400
    And match response == { <Campo>: "<Mensaje>" }

    Examples:
      | Campo         | Mensaje                                 |
      | nome          | nome não pode ficar em branco           |
      | email         | email não pode ficar em branco          |
      | password      | password não pode ficar em branco       |
      | administrador | administrador deve ser 'true' ou 'false' |
