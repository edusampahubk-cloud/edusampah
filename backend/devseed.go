package main

import (
	"fmt"

	"github.com/pocketbase/pocketbase/core"
)

const devInstitution = "[Contoh] Universitas Contoh"

// seedDevInnovations loads three published sample innovations. Only runs with EDUSAMPAH_DEV=1,
// so production data never mixes with samples.
func seedDevInnovations(app core.App) error {
	instCol, err := app.FindCollectionByNameOrId("institutions")
	if err != nil {
		return err
	}
	inst, err := app.FindFirstRecordByData(instCol, "name", devInstitution)
	if err == nil {
		return nil // already seeded
	}
	inst = core.NewRecord(instCol)
	inst.Set("name", devInstitution)
	inst.Set("short_name", "CONTOH")
	if err := app.Save(inst); err != nil {
		return fmt.Errorf("dev institution: %w", err)
	}

	col, err := app.FindCollectionByNameOrId("innovations")
	if err != nil {
		return err
	}
	common := map[string]any{
		"institution": inst.Id, "status": "terbit", "source": "dashboard", "year": 2026,
		"roles":          "Mahasiswa merancang dan mendampingi, RT/RW menggerakkan warga, kader PKK memantau setiap minggu.",
		"sustainability": "Dikelola kader PKK setempat dengan jadwal piket mingguan setelah KKN selesai.",
		"docs_url":       "https://drive.google.com/drive/folders/contoh",
	}
	rows := []map[string]any{
		{
			"title": "[Contoh] Bank Sampah Digital RW 05", "regency": "Kota Bandung", "district": "Coblong", "village": "Dago", "rw": "RW 05",
			"types": []string{"digital", "kelembagaan"}, "aspects": []string{"anorganik", "pengumpulan"}, "stakeholders": []string{"mahasiswa", "rt_rw", "bank_sampah"},
			"description": "Pencatatan setoran bank sampah memakai formulir daring sehingga saldo warga bisa dicek dari HP.",
			"before":      "Setoran dicatat di buku, sering hilang.", "after": "Setoran tercatat rapi dan warga lebih rajin menyetor.",
			"households": 60, "volume_before": 120, "volume_after": 85, "featured": true, "award": "Juara 1",
		},
		{
			"title": "[Contoh] Kompos Takakura Warga", "regency": "Kabupaten Bandung", "district": "Cileunyi", "village": "Cibiru Wetan", "rw": "RW 02",
			"types": []string{"teknologi"}, "aspects": []string{"organik", "pemilahan"}, "stakeholders": []string{"mahasiswa", "pkk"},
			"description": "Pelatihan dan pembagian keranjang Takakura untuk mengolah sampah dapur menjadi kompos.",
			"before":      "Sampah dapur dicampur dan dibuang ke TPS.", "after": "Sampah dapur diolah menjadi kompos untuk tanaman.",
			"households": 40, "volume_before": 80, "volume_after": 50, "lat": -6.9312, "lng": 107.7205,
		},
		{
			"title": "[Contoh] Sekolah Pilah Sampah", "regency": "Kota Cimahi", "district": "Cimahi Tengah", "village": "Setiamanah", "rw": "RW 08",
			"types": []string{"sosial"}, "aspects": []string{"edukasi", "pemilahan"}, "stakeholders": []string{"mahasiswa", "sekolah"},
			"description": "Edukasi pemilahan sampah dengan tiga wadah di sekolah dasar dan lingkungan sekitarnya.",
			"before":      "Siswa belum mengenal jenis sampah.", "after": "Setiap kelas memiliki tiga wadah sampah terpilah.",
			"households": 25,
		},
	}
	for _, row := range rows {
		r := core.NewRecord(col)
		r.Load(common)
		r.Load(row)
		if err := app.Save(r); err != nil {
			return fmt.Errorf("dev innovation %v: %w", row["title"], err)
		}
	}
	return nil
}
