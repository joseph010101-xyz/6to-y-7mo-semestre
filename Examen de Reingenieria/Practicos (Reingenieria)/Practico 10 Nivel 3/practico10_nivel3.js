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

// Objeto de países con información completa
const countriesData = [
    {
        name: "Finland",
        capital: "Helsinki",
        population: 5540720,
        languages: ["Finnish", "Swedish"]
    },
    {
        name: "Estonia",
        capital: "Tallinn",
        population: 1326535,
        languages: ["Estonian"]
    },
    {
        name: "Sweden",
        capital: "Stockholm",
        population: 10353442,
        languages: ["Swedish"]
    },
    {
        name: "Denmark",
        capital: "Copenhagen",
        population: 5831404,
        languages: ["Danish"]
    },
    {
        name: "Norway",
        capital: "Oslo",
        population: 5421241,
        languages: ["Norwegian"]
    }
];

console.log("PRACTICO 10 - NIVEL 3");

// EJERCICIO 1: Desestructurar el objeto países
console.log("\nEJERCICIO 1: Desestructurar países\n");
console.log("-".repeat(70));

countriesData.forEach((country) => {
    // Desestructuración del objeto
    const { name, capital, population, languages } = country;
    
    console.log(`Pais: ${name}`);
    console.log(`  Capital: ${capital}`);
    console.log(`  Poblacion: ${population.toLocaleString()}`);
    console.log(`  Idiomas: ${languages.join(", ")}`);
    console.log("");
});

// EJERCICIO 2: Desestructurar array de estudiante en una línea
console.log("\nEJERCICIO 2: Desestructurar array del estudiante\n");
console.log("-".repeat(70));

const student = ["David", ["HTM", "CSS", "JS", "React"], [98, 85, 90, 95]];

// Desestructuración en una línea
const [name, skills, [, , jsScore, reactScore]] = student;

console.log(name, skills, jsScore, reactScore);

console.log("\nDetalle:");
console.log(`  Nombre: ${name}`);
console.log(`  Habilidades: ${skills.join(", ")}`);
console.log(`  Puntuacion JS: ${jsScore}`);
console.log(`  Puntuacion React: ${reactScore}`);

// EJERCICIO 3: Convertir array en objetos estructurados
console.log("\n" + "=".repeat(70));
console.log("\nEJERCICIO 3: Convertir array a objetos\n");
console.log("-".repeat(70));

const students = [
    ["David", ["HTM", "CSS", "JS", "React"], [98, 85, 90, 95]],
    ["John", ["HTM", "CSS", "JS", "React"], [85, 80, 85, 80]],
];

// Función para convertir array a objeto
function convertArrayToObject(studentsArray) {
    return studentsArray.map(([name, skills, scores]) => ({
        name,
        skills,
        scores
    }));
}

const convertedStudents = convertArrayToObject(students);

console.log("Resultado de la conversión:");
console.log(convertedStudents);

console.log("\nDetalle de cada estudiante:");
convertedStudents.forEach((student, index) => {
    const { name, skills, scores } = student;
    console.log(`\nEstudiante ${index + 1}:`);
    console.log(`  Nombre: ${name}`);
    console.log(`  Habilidades: ${skills.join(", ")}`);
    console.log(`  Puntuaciones: ${scores.join(", ")}`);
});
