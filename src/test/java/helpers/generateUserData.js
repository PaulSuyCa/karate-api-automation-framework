function fn(options) {
  var uuid = (Java.type('java.util.UUID').randomUUID() + '').replace(/-/g, '');
  var profile = karate.read('classpath:resources/dataPath/serverUsuarios/' +
    (karate.env === 'cert' ? 'Certificacion' : 'Desarrollo') + '/userDefaults.json');
  return {
    nome: profile.nomePrefix + uuid,
    email: 'qa_' + uuid + '@example.com',
    password: 'Qa' + uuid,
    administrador: options && options.administrador ? options.administrador : profile.administrador
  };
}
