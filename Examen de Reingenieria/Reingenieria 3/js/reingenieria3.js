
// Joseph Flores Garcia 223007021
// Función para determinar si un año es bisiesto
function esBisiesto(año) {
    // Un año es bisiesto si:
    // 1. Es divisible por 4 Y
    // 2. Si es divisible por 100, también debe ser divisible por 400
    return (año % 4 === 0 && año % 100 !== 0) || (año % 400 === 0);
}
// Función para calcular días en un mes
function diasEnMes(mes, año) {
    // Validación: verificar que el mes esté entre 1 y 12
    if (mes < 1 || mes > 12) {
        return "Error: El mes debe estar entre 1 y 12";
    }
    
    // Validación: verificar que el año sea un número positivo
    if (año < 1) {
        return "Error: El año debe ser un número positivo";
    }
    
    // Array con los días de cada mes (índice 0 = enero)
    const diasPorMes = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    
    // Si es febrero (mes 2) y el año es bisiesto, devolver 29 días
    if (mes === 2 && esBisiesto(año)) {
        return 29;
    }
    
    // Devolver los días del mes correspondiente (mes - 1 porque el array empieza en 0)
    return diasPorMes[mes - 1];
}
console.log("Días en enero 2024:", diasEnMes(1, 2024));
console.log("Días en febrero 2024 (bisiesto):", diasEnMes(2, 2024));
console.log("Días en febrero 2023 (no bisiesto):", diasEnMes(2, 2023));
console.log("Días en abril 2024:", diasEnMes(4, 2024));
console.log("Días en diciembre 2024:", diasEnMes(12, 2024));
