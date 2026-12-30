@TOTAL
@ServerUsuarios
@GetServerUsuarios
Feature: Listar y filtrar usuarios

  Background:
    * url baseServerUsuarios
    * def Cleanup = Java.type('helpers.ScenarioCleanup')
    * def cleanup = new Cleanup(baseServerUsuarios)
    * configure afterScenario = function(){ karate.get('cleanup').close() }
    * def userSchema = read('classpath:resources/schema/serverUsuarios/getUsuarios.json').usuarios[0]
    * def payload = call read('classpath:helpers/generateUserData.js')
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser

  Scenario: Listar usuarios sin filtros y validar el contrato
    Given path 'usuarios'
    When method get
    Then status 200
    And match response == { quantidade: '#number', usuarios: '#array' }
    And match each response.usuarios == userSchema
    And assert response.quantidade == response.usuarios.length
    And match response.usuarios contains user

  Scenario Outline: Buscar usuario por <Campo>
    * def filtro = user.<Campo>
    Given path 'usuarios'
    And param <Campo> = filtro
    When method get
    Then status 200
    And match response.quantidade == 1
    And match response.usuarios == '#[1]'
    And match response.usuarios[0] == user

    Examples:
      | Campo    |
      | _id      |
      | nome     |
      | email    |
      | password |

  Scenario: Buscar por todos los filtros del usuario
    Given path 'usuarios'
    And params user
    When method get
    Then status 200
    And match response.quantidade == 1
    And match response.usuarios == '#[1]'
    And match response.usuarios[0] == user

  Scenario: Filtrar por administrador
    Given path 'usuarios'
    And param administrador = user.administrador
    When method get
    Then status 200
    And match response.usuarios contains user
    And match each response.usuarios[*].administrador == user.administrador
    And assert response.quantidade == response.usuarios.length

  Scenario Outline: El filtro de texto <Campo> vacío no restringe la consulta
    Given path 'usuarios'
    And param email = user.email
    And param <Campo> = ''
    When method get
    Then status 200
    And match karate.prevRequest.url contains '<Campo>='
    And match response.quantidade == 1
    And match response.usuarios == '#[1]'
    And match response.usuarios[0] == user

    Examples:
      | Campo    |
      | _id      |
      | nome     |
      | password |

  Scenario Outline: No encontrar un valor inexistente de <Campo>
    * def absent = call read('classpath:helpers/generateUserData.js')
    * def absentId = (Java.type('java.util.UUID').randomUUID() + '').replace(/-/g, '').substring(0, 16)
    * set absent._id = absentId
    * def filtro = absent.<Campo>
    Given path 'usuarios'
    And param <Campo> = filtro
    When method get
    Then status 200
    And match response == { quantidade: 0, usuarios: [] }

    Examples:
      | Campo    |
      | _id      |
      | nome     |
      | email    |
      | password |

  Scenario Outline: Rechazar filtro <Campo> inválido
    Given path 'usuarios'
    And param <Campo> = '<Valor>'
    When method get
    Then status 400
    And match response == { <Campo>: "<Mensaje>" }

    Examples:
      | Campo         | Valor   | Mensaje                                  |
      | email         |         | email não pode ficar em branco            |
      | email         | invalido| email deve ser um email válido             |
      | administrador |         | administrador deve ser 'true' ou 'false'   |
      | administrador | invalido| administrador deve ser 'true' ou 'false'   |
