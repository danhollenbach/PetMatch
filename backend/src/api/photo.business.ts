import { BadRequestException, NotFoundException, ServiceUnavailableException } from '@nestjs/common';
import { photoQueries } from './photo.queries.js';
import type { UnitOfWork } from './repository.js';

const MAX_BYTES = 5 * 1024 * 1024;
export const photoMimes = ['image/jpeg', 'image/png'] as const;

export interface PhotoFile { buffer: Buffer; mimetype: string; originalname: string }
export interface Photo { dados: Buffer; mime: string; nome: string }

/** Valida o upload antes do banco: tamanho, MIME declarado e assinatura real do arquivo. */
export function validatePhoto(file?: PhotoFile) {
  if (!file || !Buffer.isBuffer(file.buffer) || !file.buffer.length) throw new BadRequestException('Envie o arquivo no campo foto.');
  if (file.buffer.length > MAX_BYTES) throw new BadRequestException('Foto deve ter até 5 MB.');
  const png = file.buffer.subarray(0,8).equals(Buffer.from([137,80,78,71,13,10,26,10]));
  const jpeg = file.buffer[0] === 255 && file.buffer[1] === 216 && file.buffer[2] === 255;
  if (!(png && file.mimetype === 'image/png') && !(jpeg && file.mimetype === 'image/jpeg')) {
    throw new BadRequestException('Formato inválido: envie JPEG ou PNG com assinatura correspondente.');
  }
  return { ...file, originalname: file.originalname.replace(/[^a-zA-Z0-9._-]/g, '_').slice(0,120) || 'foto' };
}

export async function getPhoto(u: UnitOfWork, animalId: number): Promise<Photo> {
  u.require('animal', { id: animalId });
  const result = await u.execute(photoQueries.get, [animalId]);
  const photo = result.rows[0];
  if (!photo) throw new NotFoundException('Animal sem foto.');
  if (result.rows.length !== 1 || !Buffer.isBuffer(photo.dados) || !photoMimes.includes(photo.mime)) {
    throw new ServiceUnavailableException('Contrato de foto inválido.');
  }
  return { dados: photo.dados, mime: photo.mime as string, nome: String(photo.nome) };
}

/** Recebe o arquivo já validado por validatePhoto (no serviço, antes de abrir a transação). */
export async function savePhoto(u: UnitOfWork, animalId: number, file: PhotoFile) {
  u.require('animal', { id: animalId });
  const result = await u.execute(photoQueries.save, [animalId, file.buffer, file.mimetype, file.originalname]);
  if (result.rowCount !== 1 || result.rows.length !== 1) throw new ServiceUnavailableException('Contrato de gravação de foto inválido.');
  return { id_animal: animalId };
}

export async function deletePhoto(u: UnitOfWork, animalId: number) {
  u.require('animal', { id: animalId });
  await u.execute(photoQueries.delete, [animalId]);
  return { id_animal: animalId };
}
