.PHONY: all clean vitvm vitelle

all: vitvm vitelle

vitvm:
	$(MAKE) -C vitvm

vitelle:
	$(MAKE) -C vitelle

clean:
	$(MAKE) -C vitvm clean
	$(MAKE) -C vitelle clean


PREFIX=/usr/local

install:
	install -Dm755 -s vitvm/vitvm $(DESTDIR)$(PREFIX)/bin/vitvm
	install -Dm644 vitelle/vitelle.sym $(DESTDIR)$(PREFIX)/share/vitelle/vitelle.sym
	install -Dm755 vitelle/vitelle $(DESTDIR)$(PREFIX)/bin/vitelle

uninstall:
	rm $(DESTDIR)$(PREFIX)/bin/vitvm
	rm $(DESTDIR)$(PREFIX)/share/vitelle/vitelle.sym
	rm $(DESTDIR)$(PREFIX)/bin/vitelle
