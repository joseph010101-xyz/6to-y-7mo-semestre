// ============================================
// PRÁCTICO 9 - NIVEL 2
// Métodos Avanzados de Arrays
// ============================================

// Array de países
const countries = [
  'Afghanistan', 'Albania', 'Algeria', 'Andorra', 'Angola', 'Antigua and Barbuda',
  'Argentina', 'Armenia', 'Australia', 'Austria', 'Azerbaijan', 'Bahamas',
  'Bahrain', 'Bangladesh', 'Barbados', 'Belarus', 'Belgium', 'Belize',
  'Benin', 'Bhutan', 'Bolivia', 'Bosnia and Herzegovina', 'Botswana', 'Brazil',
  'Brunei', 'Bulgaria', 'Burkina Faso', 'Burundi', 'Cambodia', 'Cameroon',
  'Canada', 'Cape Verde', 'Central African Republic', 'Chad', 'Chile', 'China',
  'Colombia', 'Comoros', 'Congo', 'Costa Rica', 'Croatia', 'Cuba',
  'Cyprus', 'Czech Republic', 'Denmark', 'Djibouti', 'Dominica', 'Dominican Republic',
  'East Timor', 'Ecuador', 'Egypt', 'El Salvador', 'Equatorial Guinea', 'Eritrea',
  'Estonia', 'Ethiopia', 'Fiji', 'Finland', 'France', 'Gabon',
  'Gambia', 'Georgia', 'Germany', 'Ghana', 'Greece', 'Grenada',
  'Guatemala', 'Guinea', 'Guinea-Bissau', 'Guyana', 'Haiti', 'Honduras',
  'Hungary', 'Iceland', 'India', 'Indonesia', 'Iran', 'Iraq',
  'Ireland', 'Israel', 'Italy', 'Jamaica', 'Japan', 'Jordan',
  'Kazakhstan', 'Kenya', 'Kiribati', 'North Korea', 'South Korea', 'Kuwait',
  'Kyrgyzstan', 'Laos', 'Latvia', 'Lebanon', 'Lesotho', 'Liberia',
  'Libya', 'Liechtenstein', 'Lithuania', 'Luxembourg', 'Macedonia', 'Madagascar',
  'Malawi', 'Malaysia', 'Maldives', 'Mali', 'Malta', 'Marshall Islands',
  'Mauritania', 'Mauritius', 'Mexico', 'Micronesia', 'Moldova', 'Monaco',
  'Mongolia', 'Montenegro', 'Morocco', 'Mozambique', 'Myanmar', 'Namibia',
  'Nauru', 'Nepal', 'Netherlands', 'New Zealand', 'Nicaragua', 'Niger',
  'Nigeria', 'Norway', 'Oman', 'Pakistan', 'Palau', 'Panama',
  'Papua New Guinea', 'Paraguay', 'Peru', 'Philippines', 'Poland', 'Portugal',
  'Qatar', 'Romania', 'Russia', 'Rwanda', 'Saint Kitts and Nevis', 'Saint Lucia',
  'Saint Vincent and the Grenadines', 'Samoa', 'San Marino', 'Sao Tome and Principe',
  'Saudi Arabia', 'Senegal', 'Serbia', 'Seychelles', 'Sierra Leone', 'Singapore',
  'Slovakia', 'Slovenia', 'Solomon Islands', 'Somalia', 'South Africa', 'South Sudan',
  'Spain', 'Sri Lanka', 'Sudan', 'Suriname', 'Swaziland', 'Sweden',
  'Switzerland', 'Syria', 'Taiwan', 'Tajikistan', 'Tanzania', 'Thailand',
  'Togo', 'Tonga', 'Trinidad and Tobago', 'Tunisia', 'Turkey', 'Turkmenistan',
  'Tuvalu', 'Uganda', 'Ukraine', 'United Arab Emirates', 'United Kingdom', 'United States',
  'Uruguay', 'Uzbekistan', 'Vanuatu', 'Vatican City', 'Venezuela', 'Vietnam',
  'Yemen', 'Zambia', 'Zimbabwe'
];

// Array de productos
const products = [
  { product: "banana", price: 3 },
  { product: "mango", price: 6 },
  { product: "potato", price: "" },
  { product: "avocado", price: 8 },
  { product: "coffee", price: 10 },
  { product: "tea", price: "" }
];

console.log("=== PRACTICO 9 - NIVEL 2 ===\n");

// ============================================
// 1. PRECIO TOTAL ENCADENANDO MÉTODOS
// ============================================
console.log("1. Precio total encadenando métodos (map -> filter -> reduce):");
const totalPrice = products
  .map(item => item.price)
  .filter(price => typeof price === 'number')
  .reduce((acc, price) => acc + price, 0);

console.log("Precio total:", totalPrice);
console.log("");

// ============================================
// 2. PRECIO TOTAL USANDO SOLO REDUCE
// ============================================
console.log("2. Precio total usando solo reduce:");
const totalPriceReduce = products.reduce((acc, item) => {
  if (typeof item.price === 'number') {
    return acc + item.price;
  }
  return acc;
}, 0);

console.log("Precio total:", totalPriceReduce);
console.log("");

// ============================================
// 3. FUNCIÓN categorizeCountries
// ============================================
console.log("3. Función categorizeCountries:");

const categorizeCountries = (pattern) => {
  return countries.filter(country => 
    country.toLowerCase().includes(pattern.toLowerCase())
  );
};

console.log("Países con 'land':", categorizeCountries('land'));
console.log("Países con 'ia':", categorizeCountries('ia'));
console.log("Países con 'island':", categorizeCountries('island'));
console.log("Países con 'stan':", categorizeCountries('stan'));
console.log("");

// ============================================
// 4. FUNCIÓN PARA CONTAR LETRAS INICIALES
// ============================================
console.log("4. Función que cuenta letras iniciales:");

const countInitialLetters = () => {
  const letterCount = countries.reduce((acc, country) => {
    const firstLetter = country[0].toUpperCase();
    
    const existingEntry = acc.find(item => item.letter === firstLetter);
    
    if (existingEntry) {
      existingEntry.count++;
    } else {
      acc.push({ letter: firstLetter, count: 1 });
    }
    
    return acc;
  }, []);
  
  return letterCount.sort((a, b) => a.letter.localeCompare(b.letter));
};

const initialLetters = countInitialLetters();
console.log("Letras iniciales y cantidad:");
console.log(initialLetters);
console.log("");

// ============================================
// 5. FUNCIÓN getFirstTenCountries
// ============================================
console.log("5. getFirstTenCountries:");

const getFirstTenCountries = () => {
  return countries.slice(0, 10);
};

console.log(getFirstTenCountries());
console.log("");

// ============================================
// 6. FUNCIÓN getLastTenCountries
// ============================================
console.log("6. getLastTenCountries:");

const getLastTenCountries = () => {
  return countries.slice(-10);
};

console.log(getLastTenCountries());
console.log("");

// ============================================
// 7. LETRA MÁS USADA COMO INICIAL
// ============================================
console.log("7. Letra más usada como inicial:");

const getMostFrequentInitial = () => {
  const letterCount = countInitialLetters();
  
  const mostFrequent = letterCount.reduce((max, current) => {
    return current.count > max.count ? current : max;
  });
  
  return mostFrequent;
};

const mostFrequentLetter = getMostFrequentInitial();
console.log(`La letra más usada es '${mostFrequentLetter.letter}' con ${mostFrequentLetter.count} países`);

const exampleCountries = countries
  .filter(country => country[0].toUpperCase() === mostFrequentLetter.letter)
  .slice(0, 5);
console.log("Ejemplos:", exampleCountries.join(", "));