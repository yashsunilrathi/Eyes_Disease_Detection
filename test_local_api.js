// Test the local prediction API
const url = 'http://localhost:3000/api/predict';

console.log('Testing local prediction API...');

// Test GET
fetch(url)
  .then(res => {
    console.log('GET status:', res.status);
    return res.json();
  })
  .then(data => {
    console.log('GET response:', data);
  })
  .catch(err => {
    console.log('GET error:', err.message);
  });

// Test POST with empty form data
const formData = new FormData();

fetch(url, {
  method: 'POST',
  body: formData
})
  .then(res => {
    console.log('POST status:', res.status);
    return res.json();
  })
  .then(data => {
    console.log('POST response:', data);
  })
  .catch(err => {
    console.log('POST error:', err.message);
  });