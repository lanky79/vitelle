CC=valac
TARGET=vitvm

$(TARGET): 
	$(CC) --vapidir=. -X -Wno-int-conversion -X -w -X -O2 -X -lm libconsole.h libconsole.c console.vala atom.vala vec.vala frame.vala list.vala memory.vala standard.vala vm.vala -o $(TARGET)

clean:
	rm -f $(TARGET)
