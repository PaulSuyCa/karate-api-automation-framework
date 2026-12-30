@TOTAL
@ServerUsuarios
@DeleteServerUsuariosId
Feature: Eliminar usuarios y validar restricciones

  Background:
    * url baseServerUsuarios
    * def Cleanup = Java.type('helpers.ScenarioCleanup')
    * def cleanup = new Cleanup(baseServerUsuarios)
    * configure afterScenario = function(){ karate.get('cleanup').close() }
    * def userSchema = read('classpath:resources/schema/serverUsuarios/getUsuarios.json').usuarios[0]

  Scenario: Eliminar usuario propio y verificar ausencia
    * def payload = call read('classpath:helpers/generateUserData.js')
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser
    Given path 'usuarios', user._id
    When method delete
    Then status 200
    And match response == { message: 'Registro excluído com sucesso' }
    Given path 'usuarios'
    And param _id = user._id
    When method get
    Then status 200
    And match response == { quantidade: 0, usuarios: [] }

  Scenario: Eliminar un usuario inexistente no elimina otro registro
    * def payload = call read('classpath:helpers/generateUserData.js')
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser
    Given path 'usuarios', user._id
    When method delete
    Then status 200
    And match response == { message: 'Registro excluído com sucesso' }
    Given path 'usuarios', user._id
    When method delete
    Then status 200
    And match response == { message: 'Nenhum registro excluído' }

  Scenario: Rechazar eliminación sin ID en el path
    Given path 'usuarios'
    When method delete
    Then status 405
    And match response.message contains 'Não é possível realizar DELETE'

  Scenario: Rechazar eliminación de usuario con carrito propio
    * def payload = call read('classpath:helpers/generateUserData.js') { administrador: 'true' }
    * def created = call read('classpath:helpers/createUser.feature') { payload: '#(payload)' }
    * def user = created.expectedUser
    Given path 'login'
    And request { email: '#(user.email)', password: '#(user.password)' }
    When method post
    Then status 200
    And match response.authorization == '#string'
    * def token = response.authorization
    * eval cleanup.trackCart(token)
    * def productName = user.nome + '_product'
    Given path 'produtos'
    And header Authorization = token
    And request { nome: '#(productName)', preco: 10, descricao: 'Producto QA efímero', quantidade: 2 }
    When method post
    Then status 201
    * def productId = response._id
    * eval cleanup.trackProduct(productId, token)
    Given path 'carrinhos'
    And header Authorization = token
    And request { produtos: [{ idProduto: '#(productId)', quantidade: 1 }] }
    When method post
    Then status 201
    * def cartId = response._id
    Given path 'usuarios', user._id
    When method delete
    Then status 400
    And match response == { message: 'Não é permitido excluir usuário com carrinho cadastrado', idCarrinho: '#(cartId)' }
