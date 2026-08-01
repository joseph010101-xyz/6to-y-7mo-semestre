// ============================================
// PRÁCTICO 10 - NIVEL 1
// Desestructuración (Destructuring)
// ============================================

// Arrays y objetos de datos
const constants = [2.72, 3.14, 9.81, 37, 100];
const countries = ["Finland", "Estonia", "Sweden", "Denmark", "Norway"];
const rectangle = {
  width: 20,
  height: 10,
  area: 200,
  perimeter: 60
};
const users = [
  {
    name: "Brook",
    scores: 75,
    skills: ["HTM", "CSS", "JS"],
    age: 16
  },
  {
    name: "Alex",
    scores: 80,
    skills: ["HTM", "CSS", "JS"],
    age: 18
  },
  {
    name: "David",
    scores: 75,
    skills: ["HTM", "CSS"],
    age: 22
  },
  {
    name: "John",
    scores: 85,
    skills: ["HTML"],
    age: 25
  },
  {
    name: "Sara",
    scores: 95,
    skills: ["HTM", "CSS", "JS"],
    age: 26
  },
  {
    name: "Martha",
    scores: 80,
    skills: ["HTM", "CSS", "JS"],
    age: 18
  },
  {
    name: "Thomas",
    scores: 90,
    skills: ["HTM", "CSS", "JS"],
    age: 20
  }
];

console.log("=== PRACTICO 10 - NIVEL 1 ===\n");

// ============================================
// 1. DESESTRUCTURAR ARRAY DE CONSTANTES
// ============================================
console.log("1. Desestructuración del array de constantes:");

const [e, pi, gravity, humanBodyTemp, waterBoilingTemp] = constants;

console.log("e:", e);
console.log("pi:", pi);
console.log("gravity:", gravity);
console.log("humanBodyTemp:", humanBodyTemp);
console.log("waterBoilingTemp:", waterBoilingTemp);
console.log("");

// ============================================
// 2. DESESTRUCTURAR ARRAY DE PAÍSES
// ============================================
console.log("2. Desestructuración del array de países:");

const [fin, est, sw, den, nor] = countries;

console.log("fin:", fin);
console.log("est:", est);
console.log("sw:", sw);
console.log("den:", den);
console.log("nor:", nor);
console.log("");

// ============================================
// 3. DESESTRUCTURAR OBJETO RECTANGLE
// ============================================
console.log("3. Desestructuración del objeto rectangle:");

const { width, height, area, perimeter } = rectangle;

console.log("width:", width);
console.log("height:", height);
console.log("area:", area);
console.log("perimeter:", perimeter);
console.log("");

// EJEMPLOS ADICIONALES CON EL ARRAY USERS
console.log("EJEMPLOS ADICIONALES:");

// Desestructurar el primer usuario
console.log("\nDesestructuración del primer usuario:");
const [firstUser] = users;
const { name, scores, skills, age } = firstUser;
console.log("Nombre:", name);
console.log("Puntuación:", scores);
console.log("Habilidades:", skills);
console.log("Edad:", age);

// Desestructurar directamente en el parámetro de una función
console.log("\nIterando usuarios con desestructuración:");
users.forEach(({ name, age, scores }) => {
  console.log(`${name} tiene ${age} años y una puntuación de ${scores}`);
});
