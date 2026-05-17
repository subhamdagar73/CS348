/* ============================================================
 * This program implements a basic 2-pass assembler
 *
 * PASS 1:
 *   - Build symbol table
 *   - Compute addresses (location counter)
 *   - Generate intermediate file
 *
 * PASS 2:
 *   - Generate object code using symbol table
 *   - Produce final object program (H/T/E records)
 * ============================================================
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define LINE_MAX 512 // Maximum size of input line
#define SYM_MAX 2048 // Maximum number of symbols allowed

/* ---------------- OPCODE TABLE ---------------- */

/*
 * Structure to hold SIC instruction mnemonic
 * and its corresponding hexadecimal opcode.
 */
typedef struct
{
    char name[8]; // Instruction name (e.g., LDA)
    char hex[3];  // Opcode value (2 hex digits)
} Opcode;

/*
 * Static opcode table for SIC machine.
 * Ends with empty entry {"", ""}.
 */
static Opcode opcode_table[] = {
    {"LDA", "00"}, {"LDX", "04"}, {"LDL", "08"}, {"STA", "0C"}, {"STX", "10"}, {"STL", "14"}, {"ADD", "18"}, {"SUB", "1C"}, {"MUL", "20"}, {"DIV", "24"}, {"COMP", "28"}, {"TIX", "2C"}, {"J", "3C"}, {"JLT", "38"}, {"JEQ", "30"}, {"JGT", "34"}, {"JSUB", "48"}, {"RSUB", "4C"}, {"LDCH", "50"}, {"STCH", "54"}, {"TD", "E0"}, {"RD", "D8"}, {"WD", "DC"}, {"", ""} // sentinel
};

/* ---------------- SYMBOL TABLE ---------------- */

/*
 * Symbol table entry:
 * Stores label name and its assigned address.
 */
typedef struct
{
    char symbol[48];
    int address;
} Symbol;

static Symbol symtab[SYM_MAX]; // Array for symbols
static int sym_used = 0;       // Number of symbols used

/* ---------------- STRING UTILITIES ---------------- */

/* Remove trailing whitespace from string */
static char *trim_right(char *s)
{
    int i = (int)strlen(s) - 1;
    while (i >= 0 && isspace((unsigned char)s[i]))
        s[i--] = '\0';
    return s;
}

/* Remove leading whitespace */
static char *trim_left(char *s)
{
    while (*s && isspace((unsigned char)*s))
        s++;
    return s;
}

/* ---------------- LOOKUP FUNCTIONS ---------------- */

/*
 * Search opcode table for mnemonic.
 * If found → copy hex to out and return 1.
 * Else → return 0.
 */
static int find_opcode(const char *mn, char *out)
{
    for (int i = 0; opcode_table[i].name[0]; i++)
    {
        if (strcmp(opcode_table[i].name, mn) == 0)
        {
            strcpy(out, opcode_table[i].hex);
            return 1;
        }
    }
    return 0;
}

/*
 * Search symbol table.
 * Return address if found, else -1.
 */
static int find_symbol(const char *name)
{
    for (int i = 0; i < sym_used; i++)
        if (strcmp(symtab[i].symbol, name) == 0)
            return symtab[i].address;
    return -1;
}

/*
 * Add a new symbol if not already present.
 */
static void add_symbol(const char *name, int addr)
{
    if (find_symbol(name) != -1)
        return; // Avoid duplicates

    strncpy(symtab[sym_used].symbol, name, 47);
    symtab[sym_used].address = addr;
    sym_used++;
}

/* ---------------- PASS 1 ---------------- */

/*
 * PASS 1 responsibilities:
 *  - Assign addresses using location counter
 *  - Build symbol table
 *  - Produce intermediate file
 *  - Calculate program length
 */
static int first_pass(const char *src,
                      int *start,
                      int *length,
                      char *pname,
                      int *entry)
{
    FILE *fp = fopen(src, "r");                 // Source program
    FILE *mid = fopen("intermediate.txt", "w"); // Intermediate file
    if (!fp || !mid)
        return 0;

    char line[LINE_MAX];
    int loc = 0; // Location counter
    *start = 0;
    *entry = -1;
    pname[0] = '\0';

    while (fgets(line, sizeof(line), fp))
    {
        trim_right(line);

        // Skip comment lines (start with '.')
        if (line[0] == '.')
        {
            fprintf(mid, "%s\n", line);
            continue;
        }

        char label[48] = "";
        char opcode[32] = "";
        char operand[128] = "";

        char *ptr = trim_left(line);
        int has_lbl = !isspace((unsigned char)line[0]);

        // If line starts without space → assume label exists
        if (has_lbl)
            sscanf(ptr, "%47s %31s %[^\n]", label, opcode, operand);
        else
            sscanf(ptr, "%31s %[^\n]", opcode, operand);

        // START directive sets beginning address
        if (strcmp(opcode, "START") == 0)
        {
            loc = (int)strtol(operand, NULL, 16);
            *start = loc;
            if (label[0])
                strncpy(pname, label, 6);

            fprintf(mid, "%04X %-8s %-8s %s\n", loc, label, opcode, operand);
            *entry = loc;
            continue;
        }

        // Write current line with location counter
        fprintf(mid, "%04X %-8s %-8s %s\n", loc, label, opcode, operand);

        // Add label to symbol table
        if (label[0])
            add_symbol(label, loc);

        char dump[4];

        // Increment LOCCTR based on instruction/directive size
        if (find_opcode(opcode, dump) || strcmp(opcode, "WORD") == 0)
            loc += 3; // SIC instructions are 3 bytes
        else if (strcmp(opcode, "RESW") == 0)
            loc += 3 * atoi(operand);
        else if (strcmp(opcode, "RESB") == 0)
            loc += atoi(operand);
        else if (strcmp(opcode, "BYTE") == 0)
        {
            // Character constant
            if (operand[0] == 'C')
                loc += (int)(strchr(operand + 2, '\'') - (operand + 2));
            // Hex constant
            else
                loc += ((int)(strchr(operand + 2, '\'') - (operand + 2)) + 1) / 2;
        }
        else if (strcmp(opcode, "END") == 0)
            break;
        else
            loc += 3; // Default size
    }

    *length = loc - *start;

    fclose(fp);
    fclose(mid);

    // Write symbol table to file
    FILE *st = fopen("symtab.txt", "w");
    for (int i = 0; i < sym_used; i++)
        fprintf(st, "%-10s %04X\n", symtab[i].symbol, symtab[i].address);
    fclose(st);

    return 1;
}

/* ---------------- PASS 2 ---------------- */

/*
 * PASS 2 responsibilities:
 *  - Read intermediate file
 *  - Generate object code
 *  - Create Header (H), Text (T), and End (E) records
 */
static int second_pass(int start, int len, char *pname, int entry)
{
    FILE *mid = fopen("intermediate.txt", "r");
    FILE *obj = fopen("output.obj", "w");
    if (!mid || !obj)
        return 0;

    // Write Header record
    char hname[7] = "      ";
    if (pname)
        strncpy(hname, pname, 6);
    fprintf(obj, "H%-6s%06X%06X\n", hname, start, len);

    char line[LINE_MAX];
    char text[1024] = "";
    int tstart = -1, tlen = 0;

    while (fgets(line, sizeof(line), mid))
    {
        trim_right(line);

        if (line[0] == '.' || strlen(line) < 4)
            continue;

        int addr = (int)strtol(line, NULL, 16);
        char *p = trim_left(line + 4);

        char a[48] = "", op[32] = "", opd[128] = "";
        sscanf(p, "%47s %31s %[^\n]", a, op, opd);

        // If reservation directive → flush text record
        if (!strcmp(op, "RESW") || !strcmp(op, "RESB"))
        {
            if (tlen)
            {
                fprintf(obj, "T%06X%02X%s\n", tstart, tlen, text);
                tlen = 0;
                text[0] = 0;
            }
            continue;
        }

        char obuf[32] = "", hx[4];

        // Machine instruction
        if (find_opcode(op, hx))
        {
            if (!strcmp(op, "RSUB"))
                strcpy(obuf, "4C0000");
            else
            {
                int val = 0, index = 0;

                // Check indexed addressing (LABEL,X)
                char *c = strchr(opd, ',');
                if (c)
                {
                    *c = 0;
                    if (!strcasecmp(c + 1, "X"))
                        index = 1;
                }

                val = isdigit(opd[0]) ? atoi(opd) : find_symbol(opd);

                if (index)
                    val |= 0x8000;

                sprintf(obuf, "%s%04X", hx, val & 0xFFFF);
            }
        }
        else if (!strcmp(op, "WORD"))
            sprintf(obuf, "%06X", atoi(opd) & 0xFFFFFF);
        else if (!strcmp(op, "BYTE"))
        {
            if (opd[0] == 'C')
                for (char *q = opd + 2; *q && *q != '\''; q++)
                    sprintf(obuf + strlen(obuf), "%02X", (unsigned char)*q);
            else
                strncpy(obuf, opd + 2, strlen(opd) - 3);
        }
        else if (!strcmp(op, "END"))
            break;
        else
            continue;

        int bytes = strlen(obuf) / 2;

        if (!tlen)
        {
            tstart = addr;
            text[0] = 0;
        }

        if (tlen + bytes > 30) // Max 30 bytes per text record
        {
            fprintf(obj, "T%06X%02X%s\n", tstart, tlen, text);
            tstart = addr;
            tlen = 0;
            text[0] = 0;
        }

        strcat(text, obuf);
        tlen += bytes;
    }

    if (tlen)
        fprintf(obj, "T%06X%02X%s\n", tstart, tlen, text);

    // End record
    fprintf(obj, "E%06X\n", entry >= 0 ? entry : start);

    fclose(mid);
    fclose(obj);
    return 1;
}

/* ---------------- MAIN FUNCTION ---------------- */

int main(int argc, char **argv)
{
    if (argc < 2)
    {
        printf("Usage: %s input.txt\n", argv[0]);
        return 1;
    }

    int start, len, exec;
    char name[16] = {0};

    sym_used = 0;

    if (!first_pass(argv[1], &start, &len, name, &exec))
    {
        printf("Pass 1 error\n");
        return 1;
    }

    if (!second_pass(start, len, name, exec))
    {
        printf("Pass 2 error\n");
        return 1;
    }

    printf("Assembly completed successfully\n");
    return 0;
}
