import { Controller, Delete, Get, Param, Put, Res, UploadedFile, UseInterceptors } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import type { Response } from 'express';
import { DomainService } from './domain.service.js';
import type { PhotoFile } from './photo.business.js';

/** Foto do animal (FOTO_ANIMAL, BYTEA). Mesmo fluxo das demais rotas: controller → DomainService → photo.business. */
@Controller('api/animais/:id/foto')
export class PhotoController {
  constructor(private readonly domain: DomainService) {}
  @Get()
  async get(@Param('id') id: string, @Res() response: Response) {
    const photo = await this.domain.photo(id);
    response.set({ 'Content-Type': photo.mime, 'Content-Length': photo.dados.length, 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' });
    response.send(photo.dados);
  }
  @Put()
  @UseInterceptors(FileInterceptor('foto', { limits: { fileSize: 5 * 1024 * 1024, files: 1, fields: 0 } }))
  put(@Param('id') id: string, @UploadedFile() file?: PhotoFile) { return this.domain.savePhoto(id, file); }
  @Delete()
  remove(@Param('id') id: string) { return this.domain.deletePhoto(id); }
}
