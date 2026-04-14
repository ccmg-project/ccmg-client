const http = require('http');

const data = JSON.stringify({
  email: 'test_user_123@gmail.com',
  password: 'Password123'
});

const reqRegister = http.request('http://localhost:8001/v1/auth/register', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  }
}, (res) => {
  let body = '';
  res.on('data', (chunk) => body += chunk);
  res.on('end', () => {
    console.log('Register Response:', body);
    
    // Now login
    const reqLogin = http.request('http://localhost:8001/v1/auth/login', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      }
    }, (res2) => {
      let body2 = '';
      res2.on('data', (chunk) => body2 += chunk);
      res2.on('end', () => {
        console.log('Login Response:', body2);
      });
    });
    
    reqLogin.write(data);
    reqLogin.end();
  });
});

reqRegister.write(JSON.stringify({
  email: 'test_user_123@gmail.com',
  password: 'Password123',
  name: 'Test',
  phoneNumber: '0123456789',
  gender: 'male',
  bod: '2000-01-01'
}));
reqRegister.end();
