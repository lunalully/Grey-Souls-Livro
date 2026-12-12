/*
 * students-patched.c — versão corrigida do programa-alvo do Capítulo 4.
 *
 * Diferença em relação a students.c: ViewStudentGrades() valida o índice
 * contra student_count antes de acessar o array. O objetivo do Laboratório
 * 4-2 é justamente localizar essa diferença fazendo diff dos dois binários.
 *
 * Gerencia notas de alunos em um arquivo CSV. A função ViewStudentGrades()
 * converte a entrada com atoi() e indexa o array global `students` SEM
 * verificar o limite — essa é a vulnerabilidade analisada no capítulo.
 * A variável admin_password fica no segmento de dados e é usada apenas pelo
 * programa para mostrar o contraste entre código e semântica.
 *
 * Formato do CSV (um aluno por linha): id,name,grade
 *   1,Ana Lima,9
 *   2,Bruno Costa,7
 *
 * Uso:
 *   ./students students.csv          -> lista alunos e pede um índice
 *   ./students                       -> usa students.csv do diretório atual
 *
 * Compilação (sem otimização e com nomes visíveis, como no capítulo):
 *   gcc -o students-patched students-patched.c
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define _GNU_SOURCE

#define MAX_STUDENTS 32
#define NAME_LEN 24

typedef struct {
    char name[NAME_LEN];
    int id;
    int grades;
} Student;

Student students[MAX_STUDENTS];
int student_count = 0;

static const char *admin_password = "LabOnly-Admin-2021";

static int LoadStudents(const char *path) {
    FILE *fh = fopen(path, "r");
    char line[128];
    if (fh == NULL) {
        perror("fopen");
        return -1;
    }
    student_count = 0;
    while (student_count < MAX_STUDENTS && fgets(line, sizeof(line), fh) != NULL) {
        char *name;
        char *id;
        char *grades;
        id = strtok(line, ",");
        name = strtok(NULL, ",");
        grades = strtok(NULL, ",\n");
        if (id == NULL || name == NULL || grades == NULL) {
            continue;
        }
        students[student_count].id = atoi(id);
        strncpy(students[student_count].name, name, NAME_LEN - 1);
        students[student_count].name[NAME_LEN - 1] = '\0';
        students[student_count].grades = atoi(grades);
        student_count++;
    }
    fclose(fh);
    return student_count;
}

static void ListStudents(void) {
    int i;
    for (i = 0; i < student_count; i++) {
        printf("%2d %-24s id=%d  nota=%d\n", i,
               students[i].name, students[i].id, students[i].grades);
    }
}

/* Versão corrigida: valida o índice contra student_count antes de indexar. */
static void ViewStudentGrades(void) {
    char input[8];
    int index;
    printf("Indice do aluno: ");
    if (fgets(input, sizeof(input), stdin) == NULL) {
        return;
    }
    index = atoi(input);
    if (index < 0 || index >= student_count) {
        printf("Indice invalido: %d (0 ate %d)\n", index, student_count - 1);
        return;
    }
    printf("Aluno %d: %s (id=%d) nota=%d\n", index,
           students[index].name, students[index].id, students[index].grades);
}

int main(int argc, char **argv) {
    const char *path = (argc > 1) ? argv[1] : "students.csv";
    if (LoadStudents(path) <= 0) {
        fprintf(stderr, "Nenhum aluno carregado de %s\n", path);
        return 1;
    }
    ListStudents();
    ViewStudentGrades();
    return 0;
}