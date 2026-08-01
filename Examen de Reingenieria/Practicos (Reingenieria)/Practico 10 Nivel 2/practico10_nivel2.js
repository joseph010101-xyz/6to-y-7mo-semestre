// Datos iniciales
const constants = [2.72, 3.14, 9.81, 37, 100];
const countries = ["Finland", "Estonia", "Sweden", "Denmark", "Norway"];
const rectangle = {
    width: 20,
    height: 10,
    area: 200,
    perimeter: 60,
};
const users = [
    {
        name: "Brook",
        scores: 75,
        skills: ["HTM", "CSS", "JS"],
        age: 16,
    },
    {
        name: "Alex",
        scores: 80,
        skills: ["HTM", "CSS", "JS"],
        age: 18,
    },
    {
        name: "David",
        scores: 75,
        skills: ["HTM", "CSS"],
        age: 22,
    },
    {
        name: "John",
        scores: 85,
        skills: ["HTML"],
        age: 25,
    },
    {
        name: "Sara",
        scores: 95,
        skills: ["HTM", "CSS", "JS"],
        age: 26,
    },
    {
        name: "Martha",
        scores: 80,
        skills: ["HTM", "CSS", "JS"],
        age: 18,
    },
    {
        name: "Thomas",
        scores: 90,
        skills: ["HTM", "CSS", "JS"],
        age: 20,
    },
];

console.log("=".repeat(60));
console.log("PRÁCTICO 10 - NIVEL 2");
console.log("=".repeat(60));

// EJERCICIO 1: Iterar a través del array de usuarios y obtener todas las keys del objeto utilizando la desestructuración
console.log("\n EJERCICIO 1: Obtener todas las keys de cada usuario\n");

users.forEach((user, index) => {
    // Desestructuración para obtener las keys
    const keys = Object.keys(user);
    
    console.log(`Usuario ${index + 1}:`);
    console.log(`  Nombre: ${user.name}`);
    console.log(`  Keys del objeto:`, keys);
    console.log("");
});

// Alternativa usando desestructuración directa
console.log("--- Alternativa con desestructuración completa ---\n");

users.forEach(({ name, scores, skills, age }, index) => {
    console.log(`Usuario ${index + 1}: ${name}`);
    console.log(`  Keys disponibles: name, scores, skills, age`);
    console.log(`  Valores: {name: "${name}", scores: ${scores}, skills: [${skills}], age: ${age}}`);
    console.log("");
});

// EJERCICIO 2: Encuentra las personas que tienen menos de dos habilidades

const usersWithFewSkills = users.filter(({ skills }) => skills.length < 2);

if (usersWithFewSkills.length > 0) {
    console.log(`Se encontraron ${usersWithFewSkills.length} persona(s) con menos de 2 habilidades:\n`);
    
    usersWithFewSkills.forEach(({ name, skills, age, scores }) => {
        console.log(` ${name}`);
        console.log(`   Edad: ${age} años`);
        console.log(`   Puntuación: ${scores}`);
        console.log(`   Habilidades (${skills.length}): ${skills.join(", ")}`);
        console.log("");
    });
} else {
    console.log("No se encontraron usuarios con menos de 2 habilidades.");
}
