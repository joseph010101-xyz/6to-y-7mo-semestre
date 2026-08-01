// ============================================
// PRÁCTICO 9 - NIVEL 1
// Métodos de Arrays en JavaScript
// ============================================

// Arrays de datos
const countries = ["Finland", "Sweden", "Denmark", "Norway", "IceLand"];
const names = ["Asabeneh", "Mathias", "Elias", "Brook"];
const numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
const products = [
  { product: "banana", price: 3 },
  { product: "mango", price: 6 },
  { product: "potato", price: " " },
  { product: "avocado", price: 8 },
  { product: "coffee", price: 10 },
  { product: "tea", price: "" }
];

console.log("=== PRACTICO 9 - NIVEL 1 ===\n");

// 1. Diferencias entre forEach, map, filter y reduce
console.log("1. DIFERENCIAS:");
console.log("forEach: Itera sobre cada elemento, no retorna nada");
console.log("map: Transforma cada elemento y retorna un nuevo array");
console.log("filter: Filtra elementos según condición y retorna nuevo array");
console.log("reduce: Reduce el array a un único valor\n");

// 2. Definir función callback
const printElement = (element) => {
  console.log(element);
};
console.log("2. Función callback 'printElement' definida\n");

// 3. forEach para países
console.log("3. forEach - Países:");
countries.forEach(printElement);
console.log("");

// 4. forEach para nombres
console.log("4. forEach - Nombres:");
names.forEach(printElement);
console.log("");

// 5. forEach para números
console.log("5. forEach - Números:");
numbers.forEach(printElement);
console.log("");

// 6. map - países a mayúsculas
console.log("6. map - Países a mayúsculas:");
const countriesUpperCase = countries.map(country => country.toUpperCase());
console.log(countriesUpperCase);
console.log("");

// 7. map - longitud de países
console.log("7. map - Longitud de países:");
const countriesLength = countries.map(country => country.length);
console.log(countriesLength);
console.log("");

// 8. map - números al cuadrado
console.log("8. map - Números al cuadrado:");
const numbersSquared = numbers.map(num => num ** 2);
console.log(numbersSquared);
console.log("");

// 9. map - nombres a mayúsculas
console.log("9. map - Nombres a mayúsculas:");
const namesUpperCase = names.map(name => name.toUpperCase());
console.log(namesUpperCase);
console.log("");

// 10. map - productos a precios
console.log("10. map - Productos a precios:");
const prices = products.map(item => item.price);
console.log(prices);
console.log("");

// 11. filter - países con "land"
console.log("11. filter - Países con 'land':");
const countriesWithLand = countries.filter(country => 
  country.toLowerCase().includes('land')
);
console.log(countriesWithLand);
console.log("");

// 12. filter - países con 6 caracteres
console.log("12. filter - Países con 6 caracteres:");
const countriesSixChars = countries.filter(country => country.length === 6);
console.log(countriesSixChars);
console.log("");

// 13. filter - países con 6 o más letras
console.log("13. filter - Países con 6+ letras:");
const countriesSixOrMore = countries.filter(country => country.length >= 6);
console.log(countriesSixOrMore);
console.log("");

// 14. filter - países que empiezan con "E"
console.log("14. filter - Países que empiezan con 'E':");
const countriesStartE = countries.filter(country => country.startsWith('E'));
console.log(countriesStartE);
console.log("");

// 15. filter - precios con valores
console.log("15. filter - Precios con valores:");
const validPrices = products.filter(item => 
  item.price && typeof item.price === 'number'
);
console.log(validPrices);
console.log("");

// 16. Función getStringLists
console.log("16. Función getStringLists:");
const getStringLists = (arr) => {
  return arr.filter(item => typeof item === 'string');
};
const mixedArray = [1, "hello", true, "world", 42, "test"];
console.log("Array mixto:", mixedArray);
console.log("Solo strings:", getStringLists(mixedArray));
console.log("");

// 17. reduce - suma de números
console.log("17. reduce - Suma de números:");
const sum = numbers.reduce((acc, curr) => acc + curr, 0);
console.log("Suma total:", sum);
console.log("");

// 18. reduce - concatenar países
console.log("18. reduce - Concatenar países:");
const countriesPhrase = countries.reduce((acc, curr, index) => {
  if (index === 0) return curr;
  if (index === countries.length - 1) return acc + ", y " + curr;
  return acc + ", " + curr;
}, "") + " son países del norte de Europa";
console.log(countriesPhrase);
console.log("");

// 19. Diferencia entre some y every
console.log("19. Diferencia entre some y every:");
console.log("some: Retorna true si AL MENOS UN elemento cumple la condición");
console.log("every: Retorna true si TODOS los elementos cumplen la condición\n");

// 20. some - nombres con más de 7 caracteres
console.log("20. some - Nombres con más de 7 caracteres:");
const someNamesLong = names.some(name => name.length > 7);
console.log("¿Algún nombre tiene más de 7 caracteres?", someNamesLong);
console.log("");

// 21. every - todos los países contienen "land"
console.log("21. every - Todos los países contienen 'land':");
const allContainLand = countries.every(country => 
  country.toLowerCase().includes('land')
);
console.log("¿Todos los países contienen 'land'?", allContainLand);
console.log("");

// 22. Diferencia entre find y findIndex
console.log("22. Diferencia entre find y findIndex:");
console.log("find: Retorna el PRIMER ELEMENTO que cumple la condición");
console.log("findIndex: Retorna el ÍNDICE del primer elemento que cumple la condición\n");

// 23. find - primer país con 6 letras
console.log("23. find - Primer país con 6 letras:");
const firstSixLetters = countries.find(country => country.length === 6);
console.log("Primer país con 6 letras:", firstSixLetters);
console.log("");

// 24. findIndex - posición del primer país con 6 letras
console.log("24. findIndex - Posición del primer país con 6 letras:");
const indexSixLetters = countries.findIndex(country => country.length === 6);
console.log("Posición:", indexSixLetters);
console.log("");

// 25. findIndex - posición de Norway
console.log("25. findIndex - Posición de Norway:");
const norwayIndex = countries.findIndex(country => country === "Norway");
console.log("Posición de Norway:", norwayIndex);
console.log("");

// 26. findIndex - posición de Russia
console.log("26. findIndex - Posición de Russia:");
const russiaIndex = countries.findIndex(country => country === "Russia");
console.log("Posición de Russia:", russiaIndex, "(no existe)");
