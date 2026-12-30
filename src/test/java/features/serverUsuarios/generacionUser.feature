@TOTAL
@ServerUsuarios
@GeneracionData
Feature: Generar datos de prueba independientes

  Scenario: Dos usuarios tienen datos únicos y un perfil coherente
    * def first = call read('classpath:helpers/generateUserData.js')
    * def second = call read('classpath:helpers/generateUserData.js')
    * def expectedRole = karate.env == 'cert' ? 'false' : 'true'
    * match first == { nome: '#string', email: '#string', password: '#string', administrador: '#(expectedRole)' }
    * match second == { nome: '#string', email: '#string', password: '#string', administrador: '#(expectedRole)' }
    * match first.email != second.email
    * match first.nome != second.nome
    * match first.password != second.password
