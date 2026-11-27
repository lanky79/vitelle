PREFIX ?= /usr/local
SHARE=$(PREFIX)/share/vitelle
TARGET=vitelle

$(TARGET): vitelle.in
	sed -e 's|@SHARE@|$(SHARE)|g' $< > $@

clean:
	rm -f $(TARGET)
