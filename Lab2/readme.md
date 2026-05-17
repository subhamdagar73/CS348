# SIC Two-Pass Assembler

A clean-room implementation of a **Two-Pass Assembler** for the  
**SIC (Simplified Instructional Computer)** architecture written in C.

This assembler reads an `.txt` file and produces:

- `intermediate.txt` → Generated during Pass 1  
- `symtab.txt` → Symbol table  
- `output.obj` → Final object program (H/T/E records)

### 🔹 Pass 1
- Reads source program
- Maintains location counter (LOCCTR)
- Builds symbol table
- Creates intermediate file

### 🔹 Pass 2
- Reads intermediate file
- Generates object code
- Produces final object program


## ▶️ How to Compile
gcc 230101098_twopass.c -o 230101098_twopass.exe
./230101098_twopass.exe input.txt


If successful, you will see:
```
Assembly completed successfully
```

## 📤 Output Files

### 1️⃣ intermediate.txt
Contains location counter with source lines.

### 2️⃣ symtab.txt
Symbol table generated during Pass 1.

### 3️⃣ output.obj
Final object program in standard SIC format.
