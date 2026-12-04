# Builds the design report and the two short guides. Uses latexmk when it is installed, Tectonic otherwise.
REPORT := docs/report
GUIDES := docs/guides

ifneq ($(shell command -v latexmk 2>/dev/null),)
  BUILD = cd $(1) && latexmk -pdf -interaction=nonstopmode -halt-on-error $(2)
else
  BUILD = cd $(1) && tectonic $(2)
endif

.PHONY: pdf guides clean submission release

pdf:
	$(call BUILD,$(REPORT),main.tex)

# The two short guides are supplementary. They are built on their own and never go into the submission ZIP.
guides:
	$(call BUILD,$(GUIDES),run-guide.tex)
	$(call BUILD,$(GUIDES),submission-guide.tex)
	cp $(GUIDES)/run-guide.pdf $(GUIDES)/ChinookAir-Run-Guide.pdf
	cp $(GUIDES)/submission-guide.pdf $(GUIDES)/ChinookAir-Submission-Guide.pdf

clean:
	cd $(REPORT) && rm -f *.aux *.log *.toc *.out *.fls *.fdb_latexmk *.synctex.gz *.xdv main.pdf
	cd $(GUIDES) && rm -f *.aux *.log *.toc *.out *.fls *.fdb_latexmk *.synctex.gz *.xdv *.pdf

# The implementation hand-in (section 7.2 of the guideline): one ZIP that holds the compiled jar and a
# ZIP of all the source files. The design PDF is a separate hand-in: it is rebuilt first, so the copy
# next to the ZIP always comes from the current sources.
DIST := dist
submission: pdf
	mvn -B -q clean verify
	rm -rf $(DIST) && mkdir -p $(DIST)/staging
	zip -q -r $(DIST)/staging/ChinookAir-source.zip src pom.xml checkstyle.xml README.md
	cp target/ChinookAir.jar $(DIST)/staging/
	cd $(DIST)/staging && zip -q ../ChinookAir-submission.zip ChinookAir.jar ChinookAir-source.zip
	rm -rf $(DIST)/staging
	cp $(REPORT)/main.pdf $(DIST)/ChinookAir-design.pdf
	@echo "Wrote $(DIST)/ChinookAir-submission.zip"

# Everything in one go: the two mandatory files of the hand-in plus the two guides next to them in dist/.
release: submission guides
	cp $(GUIDES)/ChinookAir-Run-Guide.pdf $(GUIDES)/ChinookAir-Submission-Guide.pdf $(DIST)/
