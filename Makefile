.PHONY: run validate clean

run:
	@echo "Running spatial ETL pipeline..."
	docker compose run --rm gdal ogr2ogr \
		-f "ESRI Shapefile" \
		output/output_storm.shp \
		Storm.geojson \
		-t_srs EPSG:3857 \
		-dialect sqlite \
		-sql @transform.sql
	@echo "ETL complete! Running validation checks..."
	$(MAKE) validate

validate:
	@echo "=================================================="
	@echo "  DATA VALIDATION & QA/QC REPORT"
	@echo "=================================================="
	@echo "[1/3] Checking Spatial Reference System & Feature Count..."
	docker compose run --rm gdal ogrinfo -so output output_storm | grep -E "Layer name|Geometry|Feature Count|PROJCRS|EPSG"
	@echo ""
	@echo "[2/3] Checking Schema Field Mappings..."
	docker compose run --rm gdal ogrinfo -so output output_storm | grep -E "material|diameter|owner"
	@echo ""
	@echo "[3/3] Spot-checking Attribute Normalization ('City of San Jose')..."
	docker compose run --rm gdal ogrinfo -al output output_storm | grep -m 3 "owner (String) = City of San Jose" || true
	@echo "=================================================="

clean:
	@echo "Cleaning output files..."
	rm -rf output/*