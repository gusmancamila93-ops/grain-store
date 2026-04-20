package com.grainstore.service;

import com.grainstore.dao.CategoriaDao;
import com.grainstore.dao.ProductoDao;
import com.grainstore.model.Categoria;
import com.grainstore.model.Producto;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public class ProductoService {
    private final ProductoDao productoDao = new ProductoDao();
    private final CategoriaDao categoriaDao = new CategoriaDao();

    public List<Producto> listarTodos()   { return productoDao.findAll(); }
    public List<Producto> listarActivos() { return productoDao.findActivos(); }
    public List<Categoria> listarCategorias() { return categoriaDao.findAll(); }

    public List<Producto> buscar(String term, Integer catId) {
        return productoDao.search(term, catId);
    }

    public Optional<Producto> buscarPorId(int id) { return productoDao.findById(id); }

    public Producto guardar(String nombre, String descripcion, int categoriaId,
                            String unidadCompra, String cantidadStr, String minimoStr,
                            String pArroba, String pLibra, String pKilo, String pUnidad,
                            String pDocena, String pDecena, String pBulto, String pLitro,
                            String pPaquete, String dulcesPaq) {
        if (nombre == null || nombre.isBlank()) throw new IllegalArgumentException("El nombre es obligatorio");
        if (unidadCompra == null || unidadCompra.isBlank()) throw new IllegalArgumentException("La unidad de compra es obligatoria");

        Categoria cat = categoriaDao.findById(categoriaId)
            .orElseThrow(() -> new IllegalArgumentException("Categoría no válida"));

        Producto p = new Producto();
        p.setNombre(nombre.trim());
        p.setDescripcion(descripcion);
        p.setCategoria(cat);
        p.setUnidadCompra(unidadCompra);
        p.setCantidad(parseBD(cantidadStr));
        p.setStockMinimo(parseBD(minimoStr));
        p.setPrecioArroba(parseBD(pArroba));
        p.setPrecioLibra(parseBD(pLibra));
        p.setPrecioKilo(parseBD(pKilo));
        p.setPrecioUnidad(parseBD(pUnidad));
        p.setPrecioDocena(parseBD(pDocena));
        p.setPrecioDecena(parseBD(pDecena));
        p.setPrecioBulto(parseBD(pBulto));
        p.setPrecioLitro(parseBD(pLitro));
        p.setPrecioPaquete(parseBD(pPaquete));
        if (dulcesPaq != null && !dulcesPaq.isBlank()) {
            try { p.setDulcesPaquete(Integer.parseInt(dulcesPaq.replaceAll("[^0-9]", ""))); }
            catch (NumberFormatException ignored) {}
        }
        p.setActivo(true);
        productoDao.create(p);
        return p;
    }

    public void actualizar(int id, String nombre, String descripcion, int categoriaId,
                           String unidadCompra, String cantidadStr, String minimoStr,
                           String pArroba, String pLibra, String pKilo, String pUnidad,
                           String pDocena, String pDecena, String pBulto, String pLitro,
                           String pPaquete, String dulcesPaq, boolean activo) {
        Producto p = productoDao.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Producto no encontrado"));
        Categoria cat = categoriaDao.findById(categoriaId)
            .orElseThrow(() -> new IllegalArgumentException("Categoría no válida"));
        p.setNombre(nombre.trim());
        p.setDescripcion(descripcion);
        p.setCategoria(cat);
        p.setUnidadCompra(unidadCompra);
        p.setCantidad(parseBD(cantidadStr));
        p.setStockMinimo(parseBD(minimoStr));
        p.setPrecioArroba(parseBD(pArroba));
        p.setPrecioLibra(parseBD(pLibra));
        p.setPrecioKilo(parseBD(pKilo));
        p.setPrecioUnidad(parseBD(pUnidad));
        p.setPrecioDocena(parseBD(pDocena));
        p.setPrecioDecena(parseBD(pDecena));
        p.setPrecioBulto(parseBD(pBulto));
        p.setPrecioLitro(parseBD(pLitro));
        p.setPrecioPaquete(parseBD(pPaquete));
        if (dulcesPaq != null && !dulcesPaq.isBlank()) {
            try { p.setDulcesPaquete(Integer.parseInt(dulcesPaq.replaceAll("[^0-9]", ""))); }
            catch (NumberFormatException ignored) {}
        }
        p.setActivo(activo);
        productoDao.update(p);
    }

    public void desactivar(int id) { productoDao.deactivate(id); }

    public int contarBajoStock() { return productoDao.countBajoStock(); }
    public int contarAgotados()  { return productoDao.countAgotados(); }

    private BigDecimal parseBD(String s) {
        if (s == null || s.isBlank()) return null;
        try { return new BigDecimal(s.replaceAll("[^0-9.]", "")); }
        catch (NumberFormatException e) { return null; }
    }
}
