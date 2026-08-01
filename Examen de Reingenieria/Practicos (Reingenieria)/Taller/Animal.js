// NIVEL 1 - Clase Animal
class Animal {
    // Constructor con propiedades: nombre, edad, color, piernas
    constructor(nombre, edad, color, piernas) {
        this.nombre = nombre;
        this.edad = edad;
        this.color = color;
        this.piernas = piernas;
    }

    // Métodos de la clase Animal
    hacerSonido() {
        return "El animal hace un sonido";
    }

    mostrarInfo() {
        return `Nombre: ${this.nombre}
Edad: ${this.edad} años
Color: ${this.color}
Piernas: ${this.piernas}`;
    }

    comer() {
        return `${this.nombre} está comiendo`;
    }

    dormir() {
        return `${this.nombre} está durmiendo`;
    }

    caminar() {
        return `${this.nombre} está caminando con sus ${this.piernas} piernas`;
    }
}

// NIVEL 1 - Clase Perro (hereda de Animal)
class Perro extends Animal {
    constructor(nombre, edad, color, piernas, raza) {
        super(nombre, edad, color, piernas);
        this.raza = raza;
    }

    // NIVEL 2 - Sobrescribir el método hacerSonido
    hacerSonido() {
        return "¡Guau! ¡Guau!";
    }

    // Métodos propios de Perro
    ladrar() {
        return `${this.nombre} está ladrando`;
    }

    buscarPelota() {
        return `${this.nombre} está buscando la pelota`;
    }

    mostrarInfo() {
        return `${super.mostrarInfo()}
Raza: ${this.raza}`;
    }
}

// NIVEL 1 - Clase Gato (hereda de Animal)
class Gato extends Animal {
    constructor(nombre, edad, color, piernas, tienePeloLargo) {
        super(nombre, edad, color, piernas);
        this.tienePeloLargo = tienePeloLargo;
    }

    // NIVEL 2 - Sobrescribir el método hacerSonido
    hacerSonido() {
        return "¡Miau! ¡Miau!";
    }

    // Métodos propios de Gato
    maullar() {
        return `${this.nombre} está maullando`;
    }

    ronronear() {
        return `${this.nombre} está ronroneando`;
    }

    araniar() {
        return `${this.nombre} está arañando`;
    }

    mostrarInfo() {
        return `${super.mostrarInfo()}
Pelo largo: ${this.tienePeloLargo ? "Sí" : "No"}`;
    }
}

// ==================== EJEMPLOS DE USO ====================

// Crear instancias
const miPerro = new Perro("Firulais", 3, "Marrón", 4, "Labrador");
const miGato = new Gato("Michi", 2, "Negro", 4, true);

console.log("========== INFORMACIÓN DEL PERRO ==========");
console.log(miPerro.mostrarInfo());
console.log("Sonido:", miPerro.hacerSonido());
console.log(miPerro.ladrar());
console.log(miPerro.buscarPelota());
console.log(miPerro.comer());

console.log("\n========== INFORMACIÓN DEL GATO ==========");
console.log(miGato.mostrarInfo());
console.log("Sonido:", miGato.hacerSonido());
console.log(miGato.maullar());
console.log(miGato.ronronear());
console.log(miGato.dormir());

// Demostración del polimorfismo
console.log("\n========== POLIMORFISMO ==========");
const animales = [miPerro, miGato];
animales.forEach(animal => {
    console.log(`${animal.nombre} dice: ${animal.hacerSonido()}`);
});
