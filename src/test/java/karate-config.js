function fn() {
  var env = karate.env || 'dev';
  if (env !== 'dev' && env !== 'cert') {
    throw new Error('karate.env must be dev or cert');
  }

  // The integration runner validates an explicitly configured loopback target.
  // No default public API: compatibility tests use their own local fixture URL.
  var baseServerUsuarios = karate.properties['serverest.baseUrl'] || '';
  karate.configure('connectTimeout', 5000);
  karate.configure('readTimeout', 5000);
  karate.configure('followRedirects', false);

  return {
    env: env,
    baseServerUsuarios: baseServerUsuarios,
    dataPath: env === 'dev' ? 'Desarrollo' : 'Certificacion'
  };
}
